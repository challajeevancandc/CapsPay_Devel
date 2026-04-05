# CPY-2727: Sick Time Live Balances - Knowledge Base & Model Training Dataset

**Purpose:** Training data for AI assistants, chatbots, and knowledge base systems  
**Project:** CapsPay Sick Time Live Balances  
**Version:** 1.0  
**Date:** April 5, 2026  

---

## Training Dataset Structure

This document provides Q&A pairs, intents, entities, and conversation flows that can be used to train:
- AI chatbots
- Virtual assistants
- Knowledge base systems
- Support ticket routing systems
- Automated help systems

---

## Intent Classification Training Data

### Intent: sick_time_balance_inquiry

**Training Phrases:**
- "What is my sick time balance?"
- "How many sick hours do I have?"
- "Check my sick leave balance"
- "Show me my sick time"
- "How much sick leave have I accrued?"
- "Sick time balance"
- "View sick hours"
- "Current sick time"
- "Sick leave available"
- "How many sick days can I use?"

**Response Template:**
```
Your current sick time balance is {balance} hours. This includes:
- Previous balance: {previous_balance} hours
- Accrued this period: {accrued} hours
- Used this period: {used} hours
- Current balance: {current_balance} hours

Last updated: {update_date}
```

**Entity Extraction:**
- employee_id: Extracted from user context
- sick_time_type: "Regular", "Chicago", "West Hollywood", "SF"
- date_range: Optional time period filter

---

### Intent: sick_time_accrual_question

**Training Phrases:**
- "How does sick time accrue?"
- "When do I earn sick time?"
- "Sick time accrual rate"
- "How much sick time do I earn per hour?"
- "What's my sick time accrual rate?"
- "Calculate my sick time accrual"
- "How is sick time calculated?"
- "Sick leave earning rules"
- "Accrual calculation"
- "How do I accumulate sick time?"

**Response Template:**
```
Sick time accrues based on hours worked:

{jurisdiction} Sick Time:
- Accrual rate: 1 hour per {accrual_rate_denominator} hours worked
- Example: Working 80 hours earns {accrual_example} hours of sick time

Your accrual is calculated automatically when your paycheck is processed.
```

**Knowledge Base:**
- Regular: 1 hour per 40 hours worked
- Chicago: 1 hour per 40 hours worked
- West Hollywood: 1 hour per 30 hours worked
- California (SF): 1 hour per 30 hours worked

---

### Intent: sick_time_usage_question

**Training Phrases:**
- "How do I use sick time?"
- "Can I use my sick time?"
- "Request sick leave"
- "How to take sick time?"
- "Use sick hours"
- "Apply sick time to timecard"
- "Take sick leave"
- "Use sick days"
- "Sick time approval"
- "How much sick time can I use?"

**Response Template:**
```
To use sick time:
1. Contact your supervisor to request time off
2. Your supervisor approves the request
3. Sick time is entered on your timecard
4. Your balance will be reduced when your check is processed

Current available balance: {balance} hours

Note: You cannot use more sick time than your current balance.
```

---

### Intent: check_stub_sick_time_question

**Training Phrases:**
- "Why does my check stub show different sick time?"
- "Sick time on check is wrong"
- "Check stub sick time balance"
- "Paycheck sick hours don't match"
- "Sick time discrepancy on check"
- "My sick balance changed on my paycheck"
- "Check shows wrong sick time"
- "Paycheck sick time error"

**Response Template:**
```
The sick time balance on your check stub shows:
- Your balance BEFORE this check was processed
- Hours ACCRUED during this pay period
- Hours USED during this pay period  
- Your NEW balance AFTER this check

This is a snapshot at the time your check was issued. If you've received additional checks or had adjustments, your current balance may be different.

Would you like me to show your complete sick time history?
```

---

### Intent: sick_time_reprint_question

**Training Phrases:**
- "Reprinted check has different sick time"
- "Reprint shows wrong balance"
- "Sick time changed on reprint"
- "Reprinted check stub balance wrong"
- "Different sick time on duplicate check"

**Response Template:**
```
⚠️ IMPORTANT: Reprinted checks should show the SAME sick time balance as the original check.

If you're seeing a different balance on a reprint, this is a system error.

I'm escalating this to our technical team immediately. 

Please provide:
- Original check number: _______
- Reprint date: _______
- Original balance shown: _______
- Reprint balance shown: _______

Reference ticket: {ticket_id}
```

**Auto-Escalation:** TRUE  
**Priority:** CRITICAL

---

### Intent: void_check_sick_time_impact

**Training Phrases:**
- "What happens to sick time if check is voided?"
- "Void check sick time"
- "Sick balance after void"
- "Voided check sick leave"
- "Does voiding affect sick time?"
- "Sick time reversal"

**Response Template:**
```
When a check is voided:

1. The sick time transaction is reversed
2. Accrued hours are removed
3. Used hours are added back
4. Your balance returns to what it was BEFORE that check

Example:
- Original: 40 hours + 2 accrued - 8 used = 34 hours
- After void: Balance returns to 40 hours

If the check is reissued, sick time will be recalculated based on the reissued check.
```

---

### Intent: multiple_sick_time_types

**Training Phrases:**
- "I have two sick time types"
- "Multiple sick time balances"
- "Chicago and regular sick time"
- "Different sick leave types"
- "Why do I have multiple sick time balances?"

**Response Template:**
```
You have multiple sick time types because you work in different jurisdictions or are covered by multiple sick leave laws:

Your sick time balances:
1. {type1}: {balance1} hours (Accrual: 1 per {rate1} hours)
2. {type2}: {balance2} hours (Accrual: 1 per {rate2} hours)

Each type:
- Accrues separately based on where you work
- Can be used separately  
- Is tracked independently
- Appears on your check stub

This ensures compliance with local sick leave ordinances.
```

---

## Entity Recognition Training

### Entity: sick_time_type

**Values:**
- "Regular Sick Time"
- "Chicago Sick Time"
- "West Hollywood Sick Time"
- "SF Sick Time" / "San Francisco Sick Time"
- "California Sick Time"
- "General Sick Time"
- "Pool Sick Time"

**Synonyms:**
- "regular" → "Regular Sick Time"
- "chicago" / "CHI" → "Chicago Sick Time"
- "west hollywood" / "WeHo" / "WH" → "West Hollywood Sick Time"
- "san francisco" / "SF" / "bay area" → "SF Sick Time"

### Entity: time_period

**Patterns:**
- "this pay period"
- "last check"
- "current month"
- "year to date"
- "this year"
- "since {date}"
- "between {start_date} and {end_date}"

### Entity: sick_time_transaction_type

**Values:**
- "accrual" - Hours earned
- "usage" - Hours used
- "adjustment" - Manual correction
- "carryover" - Year-end balance transfer
- "payout" - Cash payment for unused time

---

## Conversation Flow Training

### Flow 1: Balance Inquiry

```
User: "What's my sick time balance?"

Bot: "I can help you with that. I found you have two sick time types. Which would you like to check?
     1. Regular Sick Time
     2. Chicago Sick Time
     Or say 'both' to see all balances."

User: "both"

Bot: "Here are your sick time balances:

     Regular Sick Time:
     - Current balance: 40.00 hours
     - Last updated: April 5, 2026
     
     Chicago Sick Time:
     - Current balance: 20.00 hours
     - Last updated: April 5, 2026
     
     Would you like to see:
     - Detailed history
     - Accrual details
     - Usage summary"

User: "accrual details"

Bot: "Accrual Details:
     
     Regular Sick Time:
     - Rate: 1 hour per 40 hours worked
     - Hours worked this period: 80
     - Accrued this period: 2.00 hours
     
     Chicago Sick Time:
     - Rate: 1 hour per 40 hours worked
     - Hours worked in Chicago this period: 40
     - Accrued this period: 1.00 hours
     
     These will appear on your next check."
```

### Flow 2: Check Stub Question

```
User: "My check stub shows 34 hours but I thought I had 40?"

Bot: "I can help explain that. Let me look at your most recent check...
     
     Check #12345 (Issued: April 5, 2026)
     
     Sick Time Breakdown:
     - Previous balance: 40.00 hours
     - Accrued this period: +2.00 hours
     - Used this period: -8.00 hours
     - New balance: 34.00 hours
     
     It looks like you used 8 hours of sick time during this pay period, which is why your balance decreased from 40 to 34 hours.
     
     Does this match what you expected?"

User: "Oh yes, I was sick last week. Thanks!"

Bot: "You're welcome! Your current balance is now 34 hours. Is there anything else I can help you with?"
```

### Flow 3: Error Escalation

```
User: "I reprinted my check and the sick time is different"

Bot: "⚠️ That shouldn't happen. Reprinted checks should always show the same balance as the original.
     
     This needs immediate attention. Let me collect some information:
     
     What is the check number?"

User: "Check 12345"

Bot: "Thank you. I'm pulling up check 12345...
     
     Original check issued: April 5, 2026
     Original sick time balance: 34.00 hours
     
     What balance is showing on the reprint?"

User: "It says 36 hours"

Bot: "I've confirmed this is incorrect. I'm creating an urgent support ticket now.
     
     Ticket #ST-00123 created
     Priority: CRITICAL
     Assigned to: Technical Support Team
     
     Someone will contact you within 2 hours. In the meantime, please save both copies of the check for comparison.
     
     Reference number: ST-00123
     
     Is there anything else I can help with right now?"
```

---

## FAQ Training Data

### Question-Answer Pairs

**Q: "How often is sick time calculated?"**
A: "Sick time is calculated automatically each time your paycheck is processed. When your invoice group is finalized, the system calculates any sick time you accrued (based on hours worked) and subtracts any sick time you used. This happens in real-time, so your check stub always shows your accurate balance at the time the check was issued."

**Q: "Can I use sick time if I don't have any balance?"**
A: "No, you cannot use more sick time than you have available in your balance. The system will prevent you from using sick time hours that exceed your current balance. If you need time off but don't have enough sick time, speak with your supervisor about other options like unpaid time off or vacation time."

**Q: "What happens to my sick time at the end of the year?"**
A: "Sick time carryover depends on your jurisdiction and employer policy:
- **California/Regular:** Up to 48 hours may carry over (varies by policy)
- **Chicago:** Up to 40 hours carry over
- **West Hollywood:** Specific carryover limits apply

Check with your HR department for your specific carryover limits. Hours exceeding the limit may be forfeited or paid out depending on your employer's policy."

**Q: "Why does my check show accrued sick time when I didn't work that much?"**
A: "Sick time accrual is based on ALL compensable hours, which includes:
- Regular hours worked
- Overtime hours
- Some types of paid time off
- Holiday pay (in some jurisdictions)

Check your timecard details to see all the hours that counted toward your accrual calculation."

**Q: "Can sick time be taken away?"**
A: "Once accrued, sick time generally cannot be taken away except in these situations:
- **Usage:** When you use sick time, it's deducted from your balance
- **Void/adjustment:** If a check is voided, the sick time transaction is reversed
- **Carryover limits:** Hours exceeding the maximum carryover may be forfeited
- **Termination payout:** Some jurisdictions require payout; others don't

Sick time cannot be arbitrarily reduced without a valid transaction."

**Q: "I work in multiple cities. How is my sick time calculated?"**
A: "If you work in multiple jurisdictions with different sick leave laws, you'll have separate sick time balances for each:
- Hours worked in each jurisdiction are tracked separately
- Each jurisdiction has its own accrual rate
- You'll see multiple sick time types on your check stub
- Each balance is calculated independently

Example: If you work 40 hours in Chicago and 40 hours elsewhere, you'll accrue sick time in both the Chicago sick time type and the regular sick time type."

**Q: "What's the difference between previous balance and current balance on my check?"**
A: "On your check stub:
- **Previous Balance:** Your sick time balance BEFORE this check was processed
- **Accrued This Period:** Sick time you earned during this pay period
- **Used This Period:** Sick time you took during this pay period
- **Current Balance:** Your NEW balance after this check (Previous + Accrued - Used)

The current balance on this check becomes the previous balance on your next check."

---

## Error Message Training

### Error: "Insufficient sick time balance"

**User Message:**
"You cannot use {requested_hours} hours of sick time because your current balance is only {available_hours} hours. Please reduce the sick time requested or speak with your supervisor about other options."

**Context:**
- User attempted to use more sick time than available
- Timecard validation failed
- Invoice processing blocked

**Resolution Steps:**
1. Check current balance
2. Reduce sick hours on timecard
3. OR use different pay code (vacation, unpaid time)
4. Resubmit timecard

### Error: "Sick time calculation failed"

**System Message:**
"Unable to calculate sick time for employee {employee_id} on invoice group {invoice_group_id}. Error: {error_details}"

**Context:**
- Stored procedure failed
- Database error
- Missing configuration

**Resolution Steps:**
1. Check system logs
2. Verify employee sick time configuration
3. Verify jurisdiction settings
4. Check database connectivity
5. Retry calculation
6. Escalate to development if persistent

### Warning: "Sick time balance approaching limit"

**User Message:**
"Your sick time balance ({current_balance} hours) is approaching the maximum carryover limit of {max_limit} hours. Hours exceeding this limit may be forfeited at year-end. Consider using some sick time or check your company's payout policy."

**Context:**
- Balance within 10 hours of limit
- Preventive notification
- Year-end approaching

---

## Sentiment Analysis Training

### Positive Sentiment Examples

- "Great! My sick time shows correctly on my check."
- "Thank you for explaining how sick time accrues."
- "Perfect, that answers my question about sick leave."
- "The new check stub format is much clearer."

**Classification:** POSITIVE  
**Action:** None required, user satisfied

### Negative Sentiment Examples

- "This is wrong, my sick time doesn't match!"
- "I'm frustrated that my balance keeps changing."
- "Why is this so complicated?!"
- "My sick time was taken away and I don't know why."

**Classification:** NEGATIVE  
**Action:** 
1. Acknowledge frustration
2. Gather details
3. Escalate if needed
4. Provide clear explanation
5. Offer resolution

### Urgent/Critical Sentiment Examples

- "I NEED to use sick time TODAY but the system won't let me!"
- "My reprint shows completely different numbers - this is a serious problem!"
- "This error is preventing me from getting paid!"

**Classification:** URGENT  
**Action:**
1. Immediate escalation
2. Create high-priority ticket
3. Notify supervisor/manager
4. Provide workaround if available
5. Follow up within 2 hours

---

## Machine Learning Features

### Features for Balance Prediction Model

**Input Features:**
- `employee_id`: Unique employee identifier
- `sick_time_type_id`: Type of sick time
- `hours_worked`: Hours worked in period
- `previous_balance`: Balance before this period
- `accrual_rate`: Rate of accrual (e.g., 40)
- `used_hours`: Sick hours used this period
- `jurisdiction`: Work location
- `pay_period_start`: Start date of period
- `pay_period_end`: End date of period
- `is_finalized`: Whether timecard is finalized

**Target Variable:**
- `new_balance`: Calculated sick time balance

**Model Type:** Regression  
**Algorithm:** Linear Regression (deterministic calculation)

**Formula:**
```python
new_balance = previous_balance + (hours_worked / accrual_rate) - used_hours
```

### Features for Anomaly Detection Model

**Purpose:** Detect unusual sick time patterns

**Features:**
- `unusual_accrual`: Accrual amount significantly different from average
- `unusual_usage`: Usage pattern different from historical pattern
- `balance_spike`: Sudden large increase in balance
- `balance_drop`: Sudden large decrease in balance
- `negative_balance`: Balance below zero (error condition)
- `excess_carryover`: Balance exceeding maximum limit

**Model Type:** Anomaly Detection  
**Algorithm:** Isolation Forest or One-Class SVM

**Flagging Criteria:**
- Accrual > 3 standard deviations from mean
- Usage > historical maximum
- Balance change > 50 hours in single period
- Any negative balance
- Balance > carryover limit + 10 hours

---

## Natural Language Understanding (NLU) Training

### Sample Training Data (JSON Format)

```json
{
  "training_data": [
    {
      "text": "What is my sick time balance?",
      "intent": "sick_time_balance_inquiry",
      "entities": []
    },
    {
      "text": "How much Chicago sick time do I have?",
      "intent": "sick_time_balance_inquiry",
      "entities": [
        {
          "entity": "sick_time_type",
          "value": "Chicago",
          "start": 9,
          "end": 16
        }
      ]
    },
    {
      "text": "Show me my sick leave for last month",
      "intent": "sick_time_balance_inquiry",
      "entities": [
        {
          "entity": "time_period",
          "value": "last month",
          "start": 27,
          "end": 37
        }
      ]
    },
    {
      "text": "How does sick time accrue?",
      "intent": "sick_time_accrual_question",
      "entities": []
    },
    {
      "text": "My check stub shows wrong sick time",
      "intent": "check_stub_sick_time_question",
      "entities": []
    },
    {
      "text": "Reprinted check has different balance",
      "intent": "sick_time_reprint_question",
      "entities": []
    },
    {
      "text": "What happens to sick time if I void a check?",
      "intent": "void_check_sick_time_impact",
      "entities": [
        {
          "entity": "transaction_type",
          "value": "void",
          "start": 33,
          "end": 37
        }
      ]
    }
  ]
}
```

---

## Model Performance Metrics

### Target Metrics

**Intent Classification:**
- Accuracy: > 95%
- Precision: > 90% per intent
- Recall: > 90% per intent
- F1 Score: > 90%

**Entity Extraction:**
- Accuracy: > 92%
- Precision: > 88%
- Recall: > 88%

**Sentiment Analysis:**
- Accuracy: > 90%
- False positive rate: < 5%

**Response Quality:**
- User satisfaction: > 4.0/5.0
- First-contact resolution: > 80%
- Average resolution time: < 5 minutes
- Escalation rate: < 15%

---

## Testing Dataset

### Test Queries (Unseen Data)

```
Query 1: "i need to know my sick hours"
Expected Intent: sick_time_balance_inquiry
Expected Entities: []

Query 2: "can you tell me how west hollywood sick time works?"
Expected Intent: sick_time_accrual_question
Expected Entities: [sick_time_type: "West Hollywood"]

Query 3: "my paycheck is showing incorrect sick leave"
Expected Intent: check_stub_sick_time_question
Expected Entities: []

Query 4: "reprint balance doesnt match original"
Expected Intent: sick_time_reprint_question
Expected Entities: []

Query 5: "what if i void the check what happens to my sick time"
Expected Intent: void_check_sick_time_impact
Expected Entities: [transaction_type: "void"]
```

---

## Continuous Learning

### Feedback Loop

**Collect:**
- User ratings of bot responses (1-5 stars)
- Successful vs. unsuccessful resolutions
- Escalation triggers
- Common follow-up questions

**Analyze:**
- Low-rated responses → improve training
- Frequent escalations → add FAQ
- New question patterns → create new intents
- Confusing responses → refine templates

**Improve:**
- Monthly model retraining
- Quarterly intent review
- Continuous FAQ expansion
- Regular template updates

---

## Integration Points

### Data Sources

**For Real-Time Balance:**
```sql
SELECT TOP 1 Balance, Accrued_Hours, Used_Hours, Created_On
FROM Sick_Time_Processed_History
WHERE Eor_Employee_Id = {employee_id}
  AND Sick_Time_Type_Id = {type_id}
  AND Is_Deleted = 0
ORDER BY Created_On DESC;
```

**For Check History:**
```sql
SELECT ps.Check_Number, ps.Check_Date, stph.Balance, stph.Accrued_Hours, stph.Used_Hours
FROM Sick_Time_Pay_Sheet_History stpsh
INNER JOIN Sick_Time_Processed_History stph ON stpsh.Sick_Time_Processed_History_Id = stph.Sick_Time_Processed_History_Id
INNER JOIN Pay_Sheet ps ON stpsh.Pay_Sheet_Id = ps.Pay_Sheet_Id
WHERE stpsh.Eor_Employee_Id = {employee_id}
  AND stpsh.Is_Deleted = 0
ORDER BY ps.Check_Date DESC;
```

### API Endpoints

```
GET /api/sick-time/balance/{employeeId}
GET /api/sick-time/history/{employeeId}
GET /api/sick-time/check-stub/{paySheetId}
POST /api/sick-time/calculate
```

---

## Model Deployment

### Production Checklist

- [ ] Model trained on full dataset
- [ ] Performance metrics meet targets
- [ ] Integration testing completed
- [ ] User acceptance testing passed
- [ ] Fallback responses configured
- [ ] Escalation rules defined
- [ ] Monitoring dashboards set up
- [ ] Feedback collection enabled
- [ ] Documentation updated
- [ ] Team training completed

---

**End of Training Dataset**

**For model training questions, contact:**
- ML/AI Team: ai-team@capspay.com
- Data Science: data-science@capspay.com

