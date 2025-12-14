# VPC Peering PoC – Private Access via Session Manager

This project demonstrates how to use **VPC Peering** to allow an EC2 instance in one VPC to access a **private instance** in another VPC, and how to manage the private instance using **AWS Systems Manager Session Manager**.

---

## Overview

We have **two VPCs**:

- **Requester VPC** (`peering-vpc`)

  - CIDR: `10.0.0.0/24`
  - Public subnets only
  - EC2 instance: `ec2-peering` (public subnet)

- **Accepter / Target VPC** (`peering-target-vpc`)
  - CIDR: `18.0.0.0/24`
  - Public and private subnets
  - NAT Gateway for private subnets
  - EC2 instance: `ec2-peering-target` (private subnet)

A **VPC Peering Connection** is created between these VPCs to allow traffic between:

- `10.0.0.0/24` (requester VPC)
- `18.0.0.0/24` (target VPC)

The main goals:

1. Access a **private instance** in the target VPC from an instance in the requester VPC.
2. Use **Session Manager** to connect to instances without needing direct SSH access from the internet.
3. Show the **network architecture** for this PoC.

---

## Architecture Diagram

- Both VPCs and their CIDRs
- Public and private subnets
- VPC Peering connection
- Internet Gateway and NAT Gateway
- EC2 instances and their communication flows
- Session Manager path to the private instance

![VPC Peering Architecture](img/vpc-peering.drawio.png)

---

## Components

### Requester VPC (`peering-vpc`)

- **CIDR:** `10.0.0.0/24`
- **Subnets:**
  - `10.0.0.0/27` – public (us-east-1a)
  - `10.0.0.64/27` – public (us-east-1b)
- **Route table (public-route-table):**
  - `10.0.0.0/24` → `local`
  - `0.0.0.0/0` → Internet Gateway (`peering-igw`)
  - `18.0.0.0/24` → VPC Peering (`pcx-...`)
- **Instances:**
  - `ec2-peering` (public instance, used as client / bastion if needed)

### Target VPC (`peering-target-vpc`)

- **CIDR:** `18.0.0.0/24`
- **Subnets:**
  - Public:
    - `18.0.0.0/27` – public (us-east-1a)
    - `18.0.0.64/27` – public (us-east-1b)
  - Private:
    - `18.0.0.32/27` – private (us-east-1a)
    - `18.0.0.96/27` – private (us-east-1b)
- **Internet Gateway:** `peering-target-igw`
- **NAT Gateway:** `nat-target-gateway` (for private subnets outbound to internet)
- **Route tables:**
  - `public-route-target-table` (public subnets):
    - `18.0.0.0/24` → `local`
    - `0.0.0.0/0` → Internet Gateway (`peering-target-igw`)
    - (optionally) `10.0.0.0/24` → VPC Peering (`pcx-...`) if public → requester communication is needed
  - `private-route-target-table` (private subnets):
    - `18.0.0.0/24` → `local`
    - `10.0.0.0/24` → VPC Peering (`pcx-...`)
    - `0.0.0.0/0` → NAT Gateway (`nat-target-gateway`)
- **Instances:**
  - `ec2-peering-target` (private instance, e.g. app server or DB client)

---

## VPC Peering Configuration

1. **Create the peering connection** between:

   - Requester: `peering-vpc` (`10.0.0.0/24`)
   - Accepter: `peering-target-vpc` (`18.0.0.0/24`)

2. **Route tables:**

   - In **Requester VPC** route table (`public-route-table`):

     - `Destination`: `18.0.0.0/24`
     - `Target`: `pcx-<peering-id>`

   - In **Target VPC** private route table (`private-route-target-table`):
     - `Destination`: `10.0.0.0/24`
     - `Target`: `pcx-<peering-id>`

3. **Non-overlapping CIDRs:**
   - `10.0.0.0/24` and `18.0.0.0/24` do not overlap, which is required for VPC Peering.

---

## Accept the VPC Peering Connection in the Console

After Terraform creates the VPC peering connection, you must **accept** it in the AWS console (if `auto_accept` is not enabled for cross-account or certain setups).

1. Go to **VPC Console** → **Peering connections**.
2. Find the peering connection created between:
   - Requester VPC: `peering-vpc` (`10.0.0.0/24`)
   - Accepter VPC: `peering-target-vpc` (`18.0.0.0/24`)
3. Select the peering connection and click **Accept request**.
4. Wait until its status becomes **Active**.

![Accept VPC Peering in Console](img/peering-accept.png)

Once the peering is active and routes are configured in both VPC route tables, traffic between the CIDR blocks (`10.0.0.0/24` ↔ `18.0.0.0/24`) can flow over the peering connection.

---

## Connecting to the Instance via Session Manager

Instead of opening SSH (port 22) to the internet, you can use **AWS Systems Manager Session Manager** to connect to your instances.

### Prerequisites

- The instance has **SSM Agent** installed (Amazon Linux 2/Amazon Linux usually include it by default).
- The instance IAM role has at least the **`AmazonSSMManagedInstanceCore`** policy attached.
- The instance can reach **SSM endpoints**:
  - Either via **NAT Gateway** (outbound internet to SSM public endpoints), or
  - Via **VPC Interface Endpoints** for SSM/SSMMessages/EC2Messages (no NAT required).

### Steps (Console)

1. Open the **AWS Systems Manager** console.
2. In the left menu, go to **Session Manager** → **Start session**.
3. You should see your EC2 instances that are managed by SSM.
4. Select the target instance (e.g. the one in the private subnet in `peering-target-vpc`).
5. Click **Start session**.

This opens a shell session directly in the browser, without needing SSH, bastion hosts, or open inbound ports.

![Connect Using Session Manager](img/connect-session-manager.png)

## Connecting the Requester EC2 to the Private Target EC2

From `ec2-peering` (public instance in `peering-vpc`):

1. Ensure **Security Groups**:

   - Target instance SG (in private subnet of `peering-target-vpc`):

     - Inbound rule:
       - Protocol: TCP
       - Port: e.g. `80` (HTTP) or your app port
       - Source: `10.0.0.0/24` (or the specific SG of `ec2-peering`)

   - Source instance SG (in `peering-vpc`):
     - Outbound: allow to `18.0.0.0/24` on the necessary ports (usually `0.0.0.0/0` is allowed by default).

2. From the requester instance, use the **private IP** of the target instance:

   ```bash
   curl http://<private-ip-of-ec2-peering-target>/
   ```

3. Traffic path:

   - ec2-peering → subnet route table (public-route-table)
   - Route for 18.0.0.0/24 → VPC Peering (pcx-...)
   - VPC Peering → Target VPC
   - Target private subnet route table (private-route-target-table) routes back to 10.0.0.0/24 via peering
   - Target instance receives traffic and responds
