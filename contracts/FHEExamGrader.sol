// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/* Zama official library */
import {
    FHE,
    ebool,
    euint8,
    euint16,
    externalEuint8
} from "@fhevm/solidity/lib/FHE.sol";

/* Network config (change if deploying elsewhere) */
import { SepoliaConfig } from "@fhevm/solidity/config/ZamaConfig.sol";

/**
 * @title FHEExamGrader
 * @notice Privacy-preserving exam grading:
 *         - Owner sets an encrypted answer key (euint8 per question, e.g., 0..4).
 *         - A student submits encrypted answers.
 *         - The contract homomorphically compares and returns only an encrypted score.
 *
 * Security & ACL:
 *  - Stored key elements are kept encrypted on-chain and allowed for reuse (FHE.allowThis).
 *  - For the score handle: FHE.allowThis(score) + FHE.allow(score, msg.sender)
 *    to support userDecrypt (EIP-712) without leaking plaintext.
 *
 * Notes:
 *  - No FHE operations in view/pure functions.
 *  - euint8 answers are generic (single-choice index 0..255). Adjust encoding on the frontend as needed.
 */
contract FHEExamGrader is SepoliaConfig {
    /* ---------------- Ownable ---------------- */
    address public owner;
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }

    constructor() { owner = msg.sender; }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Zero owner");
        owner = newOwner;
    }

    /* ------------- Encrypted answer key ------------- */
    euint8[] private _answerKey;
    bool private _configured;

    /* ------------------- Events --------------------- */
    event AnswerKeySet(address indexed by, uint256 questions);
    event SubmissionGraded(address indexed student, uint256 questions, bytes32 scoreHandle);

    /* ----------------- Configuration ---------------- */
    /**
     * @notice Set or rotate the encrypted answer key (one euint8 per question).
     * @param correctExt  external encrypted answers (handles), each encodes the correct option index
     * @param proof       ZK attestation produced by the Relayer SDK for this batch
     */
    function setAnswerKey(
        externalEuint8[] calldata correctExt,
        bytes calldata proof
    ) external onlyOwner {
        require(proof.length > 0, "Empty proof");
        uint256 n = correctExt.length;
        require(n > 0, "Empty key");
        require(n <= 512, "Too many questions"); // gas guard; adjust if needed

        // wipe old key
        delete _answerKey;
        _answerKey = new euint8[](n);

        // import all ciphertexts and allow contract to reuse them in future txs
        for (uint256 i = 0; i < n; i++) {
            euint8 c = FHE.fromExternal(correctExt[i], proof);
            FHE.allowThis(c);
            _answerKey[i] = c;
        }

        _configured = true;
        emit AnswerKeySet(msg.sender, n);
    }

    /* -------------------- Grading -------------------- */
    /**
     * @notice Grade an encrypted submission against the encrypted key.
     * @param answersExt  external encrypted answers (length must equal number of questions)
     * @param proof       ZK attestation for this encrypted input batch
     * @return scoreCt    encrypted score (0..questions)
     */
    function submitAnswers(
        externalEuint8[] calldata answersExt,
        bytes calldata proof
    ) external returns (euint16 scoreCt) {
        require(_configured, "Key not set");
        require(proof.length > 0, "Empty proof");
        uint256 n = _answerKey.length;
        require(answersExt.length == n, "Length mismatch");

        // sum of correct answers, using euint16 to support up to 65535 questions
        euint16 sum = FHE.asEuint16(0);

        for (uint256 i = 0; i < n; i++) {
            euint8 a = FHE.fromExternal(answersExt[i], proof);
            ebool isCorrect = FHE.eq(a, _answerKey[i]);
            // cast ebool -> {0,1} via select, then widen to euint16 and add
            euint8 incr = FHE.select(isCorrect, FHE.asEuint8(1), FHE.asEuint8(0));
            sum = FHE.add(sum, FHE.asEuint16(incr));
        }

        // ACL for result handle (needed for userDecrypt)
        FHE.allowThis(sum);            // authorize dApp
        FHE.allow(sum, msg.sender);    // authorize caller

        emit SubmissionGraded(msg.sender, n, FHE.toBytes32(sum));
        return sum;
    }

    /* -------------------- Views --------------------- */
    function isConfigured() external view returns (bool) { return _configured; }
    function questionsCount() external view returns (uint256) { return _answerKey.length; }

    function version() external pure returns (string memory) {
        return "FHEExamGrader/1.0.0-sepolia";
    }
}
