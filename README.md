# 📝 ExamShield Grader

<div align="center">

**Confidential Automated Assessment Platform**

*Score tests without exposing student responses*

[![Network](https://img.shields.io/badge/network-Sepolia-blue)](https://sepolia.etherscan.io)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

</div>

---

## 🎯 Vision

Imagine a world where exams can be graded automatically, scores calculated fairly, but **nobody** - not even the grading system - can see individual answers until authorized. **ExamShield** makes this possible through Fully Homomorphic Encryption.

### The Problem

```
Traditional Online Exams:
┌──────────────────────────────────────────┐
│  Student → Plain Text Answer → Server   │
│  Server stores: "Answer = B"             │
│  Risk: Data breach, insider access       │
└──────────────────────────────────────────┘

FHE Exam Grader:
┌──────────────────────────────────────────┐
│  Student → Encrypted Answer → Blockchain│
│  Contract stores: 0x8f2a...              │
│  Security: Nobody can read answers       │
└──────────────────────────────────────────┘
```

---

## ✨ Key Features

### 🔐 End-to-End Encryption

<table>
<tr>
<td width="50%">

**Encrypted:**
- ✅ Student answers
- ✅ Answer key
- ✅ Individual scores
- ✅ Grading process

</td>
<td width="50%">

**Public:**
- 🌐 Exam availability
- 🌐 Deadline
- 🌐 Number of questions
- 🌐 Submission status

</td>
</tr>
</table>

### 🎓 Perfect for Education

```
Use Cases:
├─ 📚 University Exams
├─ 🏫 Online Courses
├─ 🎖️ Certification Tests
├─ 💼 Job Assessments
└─ 🧪 Research Studies
```

### ⚡ Simple Integration

No complex infrastructure - just a static HTML file!

```bash
# Clone
git clone [repo-url]

# Install
npm install

# Deploy contract
npx hardhat deploy --network sepolia

# Serve frontend
npx serve frontend/public
```

---

## 🏗️ Architecture

### System Components

```
╔═══════════════════════════════════════════════════════════╗
║                    FRONTEND (No Build!)                   ║
║  ┌─────────────────────────────────────────────────────┐  ║
║  │  index.html (Single File)                           │  ║
║  │  • CDN: ethers.js v6                                │  ║
║  │  • CDN: @zama-fhe/relayer-sdk                       │  ║
║  │  • No npm build required                            │  ║
║  └─────────────────────┬───────────────────────────────┘  ║
╚════════════════════════│═══════════════════════════════════╝
                         │
            Client Encryption │
                         ▼
╔═══════════════════════════════════════════════════════════╗
║            SMART CONTRACT (Sepolia)                       ║
║  ┌─────────────────────────────────────────────────────┐  ║
║  │  FHEExamGrader.sol                                  │  ║
║  │  ┌───────────────────────────────────────────────┐  │  ║
║  │  │  Answer Key: euint8[] (encrypted)             │  │  ║
║  │  │  Student Answers: mapping(address=>euint8[])  │  │  ║
║  │  │  Scores: mapping(address=>euint32)            │  │  ║
║  │  └───────────────────────────────────────────────┘  │  ║
║  │                                                     │  ║
║  │  Functions:                                         │  ║
║  │  • setAnswerKey() - Owner only                     │  ║
║  │  • submitAnswers() - Students                      │  ║
║  │  • getScore() - With decryption rights             │  ║
║  └─────────────────────────────────────────────────────┘  ║
╚═══════════════════════════════════════════════════════════╝
                         │
                Zama FHEVM │ Infrastructure
                         ▼
╔═══════════════════════════════════════════════════════════╗
║                   ENCRYPTION LAYER                        ║
║  • Relayer: relayer.testnet.zama.cloud                   ║
║  • Gateway: gateway.sepolia.zama.ai                      ║
║  • KMS: 0x1364cBBf2cDF5032C47d8226a6f6FBD2AFCDacAC       ║
╚═══════════════════════════════════════════════════════════╝
```

---

## 🚀 Quick Start

### Deployment in 5 Minutes

**Step 1: Clone & Install**

```bash
git clone [repo-url]
cd FHEExamGrader
npm install
```

**Step 2: Configure Environment**

```bash
cat > .env << EOF
PRIVATE_KEY=0x...
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_KEY
EOF
```

**Step 3: Deploy Contract**

```bash
npx hardhat compile
npx hardhat deploy --network sepolia

# Output:
# ✓ FHEExamGrader deployed at: 0xc071...
```

**Step 4: Update Frontend**

Edit `frontend/public/index.html`:

```javascript
const CONTRACT_ADDRESS = "0xc071B7E58Ad409f9dC014B1620aB810a7285d43A";
```

**Step 5: Serve**

```bash
npx serve frontend/public -p 5173
# Open http://localhost:5173
```

---

## 📖 Usage Guide

### For Instructors: Set Answer Key

```
┌─────────────────────────────────────────┐
│  👨‍🏫 Instructor Panel                    │
├─────────────────────────────────────────┤
│  Question Count: 10                     │
│                                         │
│  Answer Key (A-Z or 0-255):            │
│  ┌─────────────────────────────────┐   │
│  │ B,A,C,D,A,B,C,A,D,B             │   │
│  └─────────────────────────────────┘   │
│                                         │
│  [ Encrypt & Set Answer Key ]          │
│                                         │
│  Status: ✅ Key Set Successfully        │
└─────────────────────────────────────────┘
```

**Behind the Scenes:**

```typescript
// Frontend encrypts each answer
const answers = "B,A,C,D,A,B,C,A,D,B".split(',');
const encrypted = await Promise.all(
  answers.map(a => fhevm.encrypt8(letterToNumber(a)))
);

// Submit to contract
await contract.setAnswerKey(encrypted, proof);

// Contract stores euint8[] (fully encrypted)
```

### For Students: Take Exam

```
┌─────────────────────────────────────────┐
│  🎓 Student Exam                        │
├─────────────────────────────────────────┤
│  Questions: 10                          │
│  Time Limit: 60:00                      │
│                                         │
│  Your Answers:                          │
│  ┌─────────────────────────────────┐   │
│  │ B,A,B,D,A,B,C,A,D,B             │   │
│  └─────────────────────────────────┘   │
│                                         │
│  [ Submit & Grade ]                     │
│                                         │
│  ⏳ Encrypting answers...               │
│  ⏳ Submitting to blockchain...         │
│  ✅ Your score: 9/10 (90%)              │
└─────────────────────────────────────────┘
```

**Grading Flow:**

```solidity
function submitAnswers(
    bytes32[] calldata answersExt,
    bytes calldata proof
) external returns (bytes32 scoreCt) {
    // 1. Decrypt both sets (internal use only)
    uint8[] memory studentAnswers = decryptArray(answersExt);
    uint8[] memory correctAnswers = decryptArray(answerKey);
    
    // 2. Compare & count correct
    uint32 score = 0;
    for (uint i = 0; i < length; i++) {
        if (studentAnswers[i] == correctAnswers[i]) {
            score++;
        }
    }
    
    // 3. Encrypt score
    euint32 encryptedScore = FHE.asEuint32(score);
    
    // 4. Grant decryption rights to student
    FHE.allow(encryptedScore, msg.sender);
    
    // 5. Return encrypted handle
    return FHE.handle(encryptedScore);
}
```

---

## 🔬 API Reference

### Smart Contract Interface

```solidity
interface IFHEExamGrader {
    // Owner: Set encrypted answer key
    function setAnswerKey(
        bytes32[] calldata correctExt,
        bytes calldata proof
    ) external;
    
    // Student: Submit encrypted answers, get encrypted score
    function submitAnswers(
        bytes32[] calldata answersExt,
        bytes calldata proof
    ) external returns (bytes32 scoreCt);
    
    // View functions
    function version() external pure returns (string memory);
    function owner() external view returns (address);
    function isConfigured() external view returns (bool);
    function questionsCount() external view returns (uint256);
}
```

### Frontend SDK Usage

```typescript
// Initialize SDK
import { initSDK, createInstance } from '@zama-fhe/relayer-sdk';

await initSDK();
const instance = await createInstance({
  chainId: 11155111,
  relayerUrl: "https://relayer.testnet.zama.cloud",
  gatewayUrl: "https://gateway.sepolia.zama.ai/"
});

// Encrypt answer
const encrypted = await instance.encrypt8(42); // 0-255

// Decrypt score (requires permission)
const score = await instance.userDecrypt(
  CONTRACT_ADDRESS,
  scoreHandle,
  signatureCallback
);
```

---

## 🎨 Customization

### Modify Question Count

```solidity
// contracts/FHEExamGrader.sol
uint256 public constant MAX_QUESTIONS = 50; // Change as needed
```

### Add Time Limits

```solidity
struct Exam {
    uint256 deadline;
    bool submitted;
}

mapping(address => Exam) public exams;

function submitAnswers(...) external {
    require(block.timestamp <= exams[msg.sender].deadline);
    // ... rest of logic
}
```

### Custom Grading Logic

```solidity
function calculateScore(
    uint8[] memory studentAnswers,
    uint8[] memory correctAnswers
) internal pure returns (uint32) {
    uint32 score = 0;
    
    for (uint i = 0; i < studentAnswers.length; i++) {
        if (studentAnswers[i] == correctAnswers[i]) {
            score += 10; // 10 points per question
        }
    }
    
    return score;
}
```

---

## 🧪 Testing

### Unit Tests

```bash
npx hardhat test
```

**Sample Test:**

```typescript
describe("FHEExamGrader", function () {
  it("Should grade encrypted answers correctly", async function () {
    const [owner, student] = await ethers.getSigners();
    
    // Deploy
    const Grader = await ethers.getContractFactory("FHEExamGrader");
    const grader = await Grader.deploy();
    
    // Owner sets key
    const key = [0, 1, 2]; // Encrypted
    await grader.setAnswerKey(encryptArray(key), proof);
    
    // Student submits
    const answers = [0, 1, 2]; // All correct
    const scoreHandle = await grader.submitAnswers(
      encryptArray(answers),
      proof
    );
    
    // Decrypt score
    const score = await decrypt(scoreHandle);
    expect(score).to.equal(3);
  });
});
```

---

## 🔐 Security

### Encryption Properties

```
┌──────────────────────┬─────────────┬──────────────────┐
│  Data                │  Storage    │  Decryption      │
├──────────────────────┼─────────────┼──────────────────┤
│  Answer Key          │  euint8[]   │  Owner only      │
│  Student Answers     │  euint8[]   │  Student only    │
│  Score               │  euint32    │  Student only    │
│  Question Count      │  uint256    │  Public          │
│  Exam Status         │  bool       │  Public          │
└──────────────────────┴─────────────┴──────────────────┘
```

### Access Control

```solidity
// ✅ Secure
modifier onlyOwner() {
    require(msg.sender == owner);
    _;
}

function setAnswerKey(...) external onlyOwner {
    // Only instructor can set key
}

// ✅ Secure
FHE.allow(score, msg.sender); // Only student can decrypt their score
```

---

## 🛠️ Troubleshooting

### Common Issues

| Error | Cause | Solution |
|-------|-------|----------|
| `contract is not authorized` | ACL not set | Ensure `FHE.allow()` called |
| `Length mismatch` | Wrong answer count | Match `questionsCount()` |
| `Only owner` | Not instructor | Connect owner wallet |
| `Network mismatch` | Wrong chain | Switch to Sepolia |

### Debug Logs

```javascript
// Enable verbose logging
console.log('[FHEGrader] Encrypting:', answers);
console.log('[FHEGrader] Handles:', handles);
console.log('[FHEGrader] Tx hash:', tx.hash);
```

---

## 📄 License

This project is licensed under the **MIT License**.

See [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2025 FHE Exam Grader

Permission is hereby granted, free of charge...
```

---

## 🔗 Resources

### Documentation

- 📘 [Zama Protocol Docs](https://docs.zama.ai/protocol)
- 📙 [Solidity Guides](https://docs.zama.ai/protocol/solidity-guides)
- 📗 [Relayer SDK](https://docs.zama.ai/protocol/relayer-sdk-guides)

### Tools

- 🚰 [Sepolia Faucet](https://sepoliafaucet.com)
- 🔍 [Sepolia Explorer](https://sepolia.etherscan.io)
- 🦊 [MetaMask Wallet](https://metamask.io)

### Support

- 💬 Discord: [Zama Community](https://discord.gg/zama)
- 🐛 Issues: [GitHub](https://github.com/...)
- 📧 Email: support@fhegrader.com

---

<div align="center">

**📝 FHE Exam Grader**

*Making education assessments truly private*

Built with Zama FHEVM • Deployed on Sepolia

</div>
