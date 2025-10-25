# Small Business Expense Tracker Smart Contract

## Overview

A robust Clarity smart contract for managing business expenses on the Stacks blockchain. This contract enables small business owners to securely record, categorize, and track expenses with full transparency and immutability.

## What It Does

- **Record Expenses**: Add expenses with amount, category, and description
- **Organize by Category**: Pre-defined categories (Travel, Meals, Office, Utilities, Other) plus custom categories
- **Track Status**: Mark expenses as active, archived, or paid
- **Generate Reports**: View total expenses by category and contract statistics
- **User Isolation**: Each user's expenses are private and secure
- **Full Control**: Update or delete your own expenses anytime

## Key Features

✅ **Secure & Immutable** - All transactions recorded on blockchain  
✅ **User-Owned** - Only you can modify your expenses  
✅ **Categorized** - Organize expenses by type for better insights  
✅ **Status Tracking** - Monitor expense lifecycle (active → paid → archived)  
✅ **Analytics** - Get category totals and contract statistics  
✅ **Error Handling** - Comprehensive validation and error codes  
✅ **Scalable** - Supports up to 1,000 expenses per user  

## Quick Start

### Add an Expense
```clarity
(contract-call? .expense-tracker add-expense u50000 "Travel" "Flight to NYC")
