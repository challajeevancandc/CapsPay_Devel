# OT Long Day Rule - Quick Reference Guide

## Method Signature
```java
List<HtgDayPunchData> checkForLongDayRule(
    CrewTimeCardHtgDetails htgDetails, 
    HtgTimecardHeaderDto tch, 
    HtgTimecardDayDto timecardDay, 
    List<HtgDayPunchData> punchList, 
    HtgOtRule otRule, 
    HtgCdRule cdRule
)
```

**Location:** `HtgServiceImpl.java` (Lines 618-792)

---

## Purpose in One Sentence
Applies penalty payments when work days exceed threshold hours, compensating employees for excessively long shifts according to union contract provisions.

---

## Algorithm in 4 Steps

1. **Check Eligibility** - Does day exceed threshold?
2. **Replace Hours** (Optional) - Zero out hours after threshold
3. **Calculate Overage** - How much over threshold?
4. **Apply Interval Penalties** - Add penalty for each interval

---

## Key Concept: What's Different from Regular OT?

| Regular OT | Long Day Penalty |
|------------|------------------|
| Multipliers on hours worked | **Fixed penalties** per interval |
| Gradual progression (1.0x → 1.5x → 2.0x) | **Sudden large payments** |
| Always calculates on hours | Can be **day's guarantee** |
| Continuous | **Interval-based** (every 15/30/60 min) |

---

## Quick Calculations

### Formula 1: HOUR-Based Penalty
```
Overage = Day Hours - Threshold
Intervals Triggered = Overage / Interval Length
Penalty Time = Intervals × Increment
Penalty Amount = Rate × Multiplier × Penalty Time
```

**Example:**
```
Day hours: 15 hours
Threshold: 14 hours
Interval: 15 minutes (0.25 hours)
Increment: 1 hour
Multiplier: 1.5X
Base rate: $25/hour

Overage = 15 - 14 = 1 hour
Intervals = 1 hour / 0.25 hour = 4 intervals
Penalty time = 4 × 1 hour = 4 hours
Penalty = $25 × 1.5 × 4 = $150
```

---

### Formula 2: DAY-Based Penalty (Guarantee)
```
Overage = Day Hours - Threshold
Intervals Triggered = Overage / Interval Length
Penalty Amount = Intervals × (Daily Guarantee / Divisor)
```

**Example:**
```
Day hours: 15.5 hours
Threshold: 14 hours
Interval: 30 minutes
Day guarantee: $300
Day type: Day/2 (half day)

Overage = 1.5 hours = 90 minutes
Intervals = 90 / 30 = 3 intervals
Each penalty = $300 / 2 = $150
Total penalty = 3 × $150 = $450
```

---

## Configuration Quick Reference

### HtgLongDayRule Fields

| Field | Values | Meaning |
|-------|--------|---------|
| **numHours** | 12, 14, 16 | Threshold hours |
| **isElapsed** | 0 or 1 | 0=work time, 1=elapsed time |
| **penaltyHours** | 0 or hours | When penalties start (optional) |
| **isReplaceHoursAfterPenalty** | 0 or 1 | 1=zero hours after threshold |
| **intervals** | 1-999 | How many intervals allowed |
| **minutesLength** | 15, 30, 60 | Interval duration |
| **dayType** | HOUR, DAY, Day/2 | Penalty basis |
| **penaltyType** | 1.5X, 2X, GUAR, NONE | Penalty method |

---

## Common Configurations

### Config 1: Every 15 Minutes After 14 Hours
```
Threshold: 14 hours (elapsed)
Penalty Type: 1.5X
Interval: 15 minutes
Intervals: 999
Replace Hours: NO

Result: Each 15 minutes over 14 hrs = 1 hour @ 1.5X pay
```

---

### Config 2: Full Day Guarantee Per 15 Minutes
```
Threshold: 14 hours (elapsed)
Penalty Type: GUAR
Interval: 15 minutes
Intervals: 999
Replace Hours: YES

Result: Each 15 minutes over 14 hrs = 1 full day's pay
        Hours after 14 hrs removed from regular OT
```

---

### Config 3: Half Day Per 30 Minutes
```
Threshold: 16 hours (elapsed)
Penalty Type: GUAR
Day Type: Day/2
Interval: 30 minutes
Replace Hours: NO

Result: Each 30 minutes over 16 hrs = half day's pay
        Regular OT continues normally
```

---

## Decision Tree

```
Start: Employee's day is complete
    │
    ▼
Is Long Day Rule configured?
    │
    ├─NO──► End (no penalty)
    │
    └─YES
        │
        ▼
    Does day exceed threshold?
    (Check elapsed OR work hours)
        │
        ├─NO──► End (no penalty)
        │
        └─YES
            │
            ▼
        Is Replace Hours ON?
            │
            ├─YES──► Zero out hours after threshold
            │        (prevents double payment)
            │
            └─NO───► Keep all hours
                     │
                     ▼
                 Calculate overage
                 (day hours - threshold)
                     │
                     ▼
                 Process intervals
                 (for each interval in overage)
                     │
                     ├─HOUR type
                     │  └─► Penalty = hours × multiplier × rate
                     │
                     └─DAY type
                        └─► Penalty = guarantee / divisor
                            │
                            ▼
                        Add to Long Day Amount
```

---

## Penalty Type Options

### 1. Multiplier-Based (1.5X, 2X, etc.)
```java
if (penaltyType.endsWith("X")) {
    // Parse "1.5X" → 1.5
    multiplier = parse(penaltyType);
    penalty = baseRate × multiplier × hours;
}
```

**Example:** 2X penalty @ $25/hr = $50/hr penalty rate

---

### 2. Guarantee-Based (GUAR)
```java
if (penaltyType == "GUAR") {
    rate = dayGuarantee / guaranteeHours;
    penalty = rate × intervals;
}
```

**Example:** $300 day / 10 hrs = $30/hr base
Every interval = 1 hour × $30 = $30

---

### 3. Prevailing Multiplier
```java
if (penaltyType == "Prevailing") {
    // Use last work punch's multiplier
    multiplier = getLastWorkPunchMultiplier();
    penalty = baseRate × multiplier × hours;
}
```

---

### 4. None (Track Only)
```java
if (penaltyType == "NONE") {
    penalty = 0;
    // Rule triggers but no payment
}
```

---

## Replace Hours Feature

### Replace OFF (isReplaceHoursAfterPenalty = 0)
```
14 hours worked
Threshold: 12 hours

Regular OT:
- Hours 0-8:   8 hrs @ 1.0x = $200
- Hours 8-12:  4 hrs @ 1.5x = $150
- Hours 12-14: 2 hrs @ 2.0x = $100
Subtotal: $450

Long Day Penalty:
- 2 hours over × $25 × 1.5 = $75

Total: $450 + $75 = $525
```

---

### Replace ON (isReplaceHoursAfterPenalty = 1)
```
14 hours worked
Threshold: 12 hours

Regular OT (modified):
- Hours 0-8:   8 hrs @ 1.0x = $200
- Hours 8-12:  4 hrs @ 1.5x = $150
- Hours 12-14: REMOVED (zeroed)
Subtotal: $350

Long Day Penalty:
- 2 hours over × $25 × 1.5 = $75

Total: $350 + $75 = $425

(Prevents "double dipping" - paying both OT and penalty)
```

---

## Day Type Examples

### HOUR
```
Increment: 1 hour
Use: Hourly penalties

15 hours worked, 14 hour threshold
1 hour overage @ 4 intervals (15 min each)
Penalty time = 4 intervals × 1 hour = 4 hours
```

---

### DAY
```
Increment: Full day's guarantee
Use: Full day as penalty

15:30 worked, 14:00 threshold
1.5 hours overage = 6 intervals (15 min each)
Penalty = 6 intervals × $300 = $1,800
```

---

### Day/2
```
Increment: Half day's guarantee
Use: Half day per interval

16:30 worked, 16:00 threshold
0.5 hours overage = 2 intervals (15 min each)
Penalty = 2 intervals × ($300 / 2) = $300
```

---

### Day/3
```
Increment: Third day's guarantee
Use: One-third day per interval

15:00 worked, 14:00 threshold
1 hour overage = 2 intervals (30 min each)
Penalty = 2 intervals × ($300 / 3) = $200
```

---

## Debugging Checklist

### Issue: No Penalty Calculated

**Check:**
1. ☐ Long day rule ID set on OT rule
2. ☐ Rule details loaded from database
3. ☐ Threshold hours (`numHours`) > 0
4. ☐ Day hours exceed threshold
5. ☐ Correct basis (elapsed vs work time)
6. ☐ Penalty type not "NONE"

**Debug Code:**
```java
System.out.println("Long Day Rule ID: " + otRule.getOtRuleLongDayId());
System.out.println("Rule Details: " + otRule.getLongDayRuleDeatils());
System.out.println("Threshold: " + longDayRule.getNumHours());
System.out.println("Day Hours: " + dayHours);
System.out.println("Exceeds: " + (dayHours.compareTo(threshold) > 0));
```

---

### Issue: Wrong Penalty Amount

**Check:**
1. ☐ Interval length correct
2. ☐ Number of intervals calculated correctly
3. ☐ Multiplier or guarantee amount
4. ☐ Rate (base vs OT rate)
5. ☐ Day type divisor (Day/2 = ÷2)

**Debug Code:**
```java
System.out.println("Overage: " + overage);
System.out.println("Interval length: " + interval);
System.out.println("Intervals triggered: " + (overage / interval));
System.out.println("Increment: " + increment);
System.out.println("Rate: " + rate);
System.out.println("Multiplier: " + multiplier);
```

---

### Issue: Hours Not Being Replaced

**Check:**
1. ☐ `isReplaceHoursAfterPenalty == 1`
2. ☐ Punch type is WORK or WORK_MEAL
3. ☐ Logic correctly zeros hours after threshold

---

### Issue: Missing Guarantee Error

**Symptom:**
```
Error: "Long Day Rule with Day option cannot be applied 
        without Guaranteed Hours"
```

**Solution:**
- Set guarantee hours on timecard day
- Or set guarantee hours on timecard header
- Or use HOUR-based penalty instead of DAY

---

## Testing Quick Reference

### Test Template
```java
// Setup
HtgLongDayRule rule = new HtgLongDayRule();
rule.setNumHours(new BigDecimal("14.0"));
rule.setIsElapsed(1);
rule.setPenaltyHours(new BigDecimal("14.0"));
rule.setIsReplaceHoursAfterPenalty(0);
rule.setIntervals(999);
rule.setMinutesLength(15);
rule.setDayType("HOUR");
rule.setPenaltyType("1.5X");

// Test data
timecardDay.setElapsedHours(new BigDecimal("15.5"));
timecardDay.setHourlyPayRate(new BigDecimal("25.00"));

// Expected
BigDecimal overage = new BigDecimal("1.5");  // 90 minutes
int intervals = 90 / 15;  // 6 intervals
BigDecimal penaltyTime = new BigDecimal("6.0");  // 6 hours
BigDecimal expected = new BigDecimal("225.00");  // $25 × 1.5 × 6
```

---

## Formula Reference Card

### Overage Calculation
```
Overage (hours) = Day Hours - Threshold Hours
Overage (minutes) = Overage × 60
```

### Intervals Triggered
```
Intervals = floor(Overage Minutes / Interval Length)
```

### HOUR Penalty
```
Penalty Time = Intervals × Increment (usually 1 hour)
Penalty $ = Base Rate × Multiplier × Penalty Time / 100
```

### DAY Penalty
```
Base Rate = Daily Guarantee / Guarantee Hours
Divisor = 1 (Day), 2 (Day/2), 3 (Day/3)
Penalty $ = (Base Rate / Divisor) × Intervals × Increment
```

---

## Common Mistakes to Avoid

### ❌ Don't Do This
```java
// DON'T check only one basis
if (elapsedHours > threshold) {
    // WRONG - need to check isElapsed flag
}
```

### ✅ Do This Instead
```java
// DO check the configured basis
if ((rule.getIsElapsed() == 1 && elapsedHours > threshold)
    || (rule.getIsElapsed() == 0 && workHours > threshold)) {
    // Process long day
}
```

---

### ❌ Don't Do This
```java
// DON'T assume HOUR type
penalty = overage × rate × multiplier;
```

### ✅ Do This Instead
```java
// DO check day type
if ("HOUR".equals(dayType)) {
    // HOUR calculation
} else {
    // DAY calculation
}
```

---

## Real-World Scenarios

### Scenario 1: SAG Feature Film - 14 Hour Day
```
Contract: SAG Theatrical
Threshold: 14 hours elapsed
Penalty: Full day's guarantee every 15 minutes
Replace: YES

Employee works 14:30:
- Regular pay: 14 hours (hours after 14 removed)
- Penalty: 2 intervals × $500 = $1,000
- Total: Regular pay + $1,000
```

---

### Scenario 2: DGA Director - 16 Hour Day
```
Contract: DGA Feature
Threshold: 16 hours elapsed
Penalty: Half day every 30 minutes
Replace: NO

Director works 17:00:
- Regular pay: 17 hours (all hours paid)
- Penalty: 2 intervals × ($600/2) = $600
- Total: Regular pay + $600
```

---

### Scenario 3: IATSE - 14 Hour Day
```
Contract: IATSE Local 600
Threshold: 14 hours elapsed
Penalty: 2X every hour
Replace: NO

Cinematographer works 16:00:
- Regular pay: 16 hours (all hours paid)
- Penalty: 2 hours × $40 × 2.0 = $160
- Total: Regular pay + $160
```

---

## Integration with Regular OT

### Flow Sequence
```
1. Calculate regular OT
   └─► Apply OT grid (1.0x, 1.5x, 2.0x)
   └─► Apply gold time
   └─► Apply COD rules

2. Check long day rule ◄── THIS STEP
   └─► If threshold exceeded:
       ├─► Replace hours (optional)
       └─► Calculate penalty

3. Calculate gross
   └─► Sum regular OT gross
   └─► Add long day penalty
   └─► Total = employee's pay
```

---

## Reporting

### Long Day Penalty Appears As
- **Timecard:** Separate line item "Long Day Penalty"
- **Paycheck:** Additional earnings line
- **Tax forms:** Included in gross wages
- **Union reports:** Tracked for compliance

### Example Timecard Display
```
Regular Hours:     14.00 hrs @ various rates = $450.00
Long Day Penalty:   --                        = $300.00
                                       Total = $750.00
```

---

## Performance Tips

- Pre-validate rule configuration (avoid null checks in loop)
- Cache guarantee and rate calculations
- Short-circuit if overage ≤ 0
- Minimize BigDecimal operations

---

## Regulatory Notes

### Union Contract Provisions
- **Purpose:** Discourage excessively long work days
- **Safety:** Prevent fatigue-related accidents
- **Rest periods:** Ensure adequate time between shifts
- **Penalties:** Financial disincentive for long days

### Common Thresholds
- **12 hours:** Less common, very strict
- **14 hours:** Most common threshold
- **16 hours:** More lenient threshold

---

## Quick Troubleshooting

| Symptom | Likely Cause | Fix |
|---------|--------------|-----|
| $0 penalty | Penalty type = NONE | Change penalty type |
| No penalty | Under threshold | Check elapsed vs work time |
| Wrong amount | Wrong interval | Verify minutesLength |
| Missing guarantee error | No guarantee set | Set guarantee hours |
| Hours not replaced | Flag = 0 | Set isReplaceHoursAfterPenalty = 1 |

---

## Code Location Reference

```
File: HtgServiceImpl.java
Package: com.capspay.service.htg.impl

Line 492-502:  Long day eligibility check
Line 618-792:  checkForLongDayRule() method
Line 641-662:  Replace hours logic
Line 672-788:  Penalty calculation loop
Line 681-708:  HOUR-based penalty
Line 709-773:  DAY-based penalty
Line 775-788:  Interval processing
```

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-04-02 | Initial quick reference created |

---

**Last Updated:** April 2, 2026  
**Document Owner:** Payroll Development Team  
**Review Frequency:** Annually (or when union contracts change)

