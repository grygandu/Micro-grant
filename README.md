Micro-Grant Smart Contract

The **Micro-Grant Smart Contract** enables transparent and decentralized distribution of small grants (micro-grants) on the **Stacks blockchain**. It allows employers, DAOs, or sponsors to create grant pools, while participants can request and receive funds trustlessly without intermediaries.  

---

Features
- **Grant Pool Creation** – Sponsors can deposit STX to fund a micro-grant pool.  
- **Grant Requests** – Participants can request funds with a purpose attached.  
- **Secure Distribution** – Approved grants are disbursed directly to recipients.  
- **Authorization Checks** – Only sponsors can approve or reject requests.  
- **Transparent Tracking** – Anyone can view available pools and requests via read-only functions.  

---

Contract Details
- **Language**: [Clarity](https://docs.stacks.co/write-smart-contracts/clarity-language)  
- **Blockchain**: [Stacks](https://www.stacks.co/)  
- **Contract Name**: `micro-grant`  

---

Functions

Public Functions
- `create-pool (amount uint)` → Create a new grant pool by funding with STX.  
- `request-grant (pool-id uint) (amount uint) (purpose (string-ascii 128))` → Submit a micro-grant request.  
- `approve-grant (request-id uint)` → Approve a pending grant request.  
- `reject-grant (request-id uint)` → Reject a pending grant request.  
- `withdraw-grant (request-id uint)` → Withdraw approved grant funds.  

Read-Only Functions
- `get-pool (id uint)` → View details of a specific grant pool.  
- `get-request (id uint)` → View details of a specific grant request.  
- `list-active-pools` → Get all currently active grant pools.  

---

Use Cases
- **Community DAOs** – Distribute small grants to contributors.  
- **Hackathons** – Award participants with quick micro-funding.  
- **Nonprofits** – Support grassroots projects with transparent funding.  
- **Startups & Sponsors** – Provide micro-grants to support builders.  

---

Example Workflow
1. **Sponsor** creates a grant pool by funding it with STX.  
2. **Participants** request micro-grants with a description.  
3. **Sponsor** reviews and approves/rejects requests.  
4. **Recipients** withdraw approved funds directly to their wallets.  

---

License
This project is licensed under the **MIT License** – feel free to use, modify, and share.  

---

 Contributing
Pull requests are welcome! If you’d like to suggest new features or improvements, please open an issue.  

---

 About
The **Micro-Grant Smart Contract** is built for fairness, efficiency, and decentralization – empowering communities to fund innovation at scale.  
