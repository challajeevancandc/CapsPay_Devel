# Meal Penalty Rule - Quick Reference Guide

## Method Signatures
```java
// Main entry point
private void applyMealPenaltyRule(
    HtgTimecardHeaderDto tch, 
    HtgMpRule mpRule, 
    HtgOtRule otRule, 
    List<HtgDayPunchData> dayPunchDataList, 
    HtgTimecardDayDto tcd, 
    CrewTimeCardHtgDetails crewTimeCardHtgDetails
)

// Core calculation
public int calcMealPenalties(
    HtgTimecardHeaderDto tch,  
    HtgMpRule mpRule, 
    HtgOtRule otRule, 
    int mealDetailIndex, 
    HtgTimecardDayDto tcd, 
    BigDecimal hoursSincePriorMeal, 
    int mealsWithPenalties,
    int mealNumber, 
    BigDecimal runningTime, 
    int isSecondHalfMP, 
    CrewTimeCardHtgDetails crewTimeCardHtgDetails
)
```

**Location:** `HtgServiceImpl.java` (Lines 1647-2300+)

---

## Purpose in One Sentence
Calculates penalty payments when legally mandated meal breaks are delayed, missed, or taken too late, ensuring compliance with California labor laws and union contracts.

---

## Algorithm in 4 Steps

1. **Track Work Hours** - Accumulate hours worked since start or last meal
2. **Detect Violation** - Compare against maximum allowed hours
3. **Apply Grace Period** - Subtract grace minutes if applicable
4. **Calculate Penalties** - Process intervals and sum penalty amounts

---

## Quick Formulas

### Basic Penalty Calculation
```
Hours Worked Before Meal = Running Total - Total Meal Time
Excess Hours = Hours Worked - Max Allowed Hours
Net Excess = Excess Hours - Grace Period
Intervals = floor(Net Excess / Interval Length)
Penalty = Intervals × Hours per Interval × Hourly Rate × Multiplier
```

### Example
```
Hours worked: 6.5 hours
Max allowed: 6.0 hours
Grace: 0 minutes
Interval: 30 minutes (0.5 hours)
Penalty: 1 hour per interval
Rate: $25/hour
Multiplier: 1.5X

Excess = 6.5 - 6.0 = 0.5 hours
Intervals = 0.5 / 0.5 = 1 interval
Penalty = 1 hour × $25 × 1.5 = $37.50
```

---

## Key Thresholds

| Requirement | California Law | SAG Theatrical | IATSE |
|-------------|----------------|----------------|-------|
| **First Meal** | 5 hours | 6 hours | 5-5.5 hours |
| **Second Meal** | 10 hours total | 6 hrs from meal 1 | Varies |
| **Penalty** | 1 hr @ regular rate | 1 hr @ prevailing | Varies |
| **Grace** | 0 minutes | 5-10 minutes | Varies |

---

## Configuration Quick Reference

### HtgMpRule Fields

| Field | Values | Meaning |
|-------|--------|---------|
| **intervalMinutes** | 15, 30, 60 | First interval length |
| **intervalMinutes2** | 30, 60 | Second interval length |
| **gracePeriod** | 0, 5, 10 | Standard grace (minutes) |
| **wrapGracePeriod** | 0, 10 | Wrap grace (minutes) |
| **maximumMealsWithPenalty** | 0, 3, 5 | Max penalties per day (0=unlimited) |
| **isMeal2SameAsMeal1** | 0 or 1 | Use same rule for both meals |

### HtgMpRuleDetail Fields

| Field | Values | Meaning |
|-------|--------|---------|
| **mealNumber** | 1, 2, 3 | Which meal period |
| **isWeeklyMeal** | 0 or 1 | 0=daily, 1=weekly tier |
| **elapsedMaxHours** | 5.0, 6.0 | Max hours before penalty |
| **elapsedMinMPs** | 1, 3, 5 | Min weekly MPs for tier |
| **elapsedMaxMPs** | 2, 4, 99 | Max weekly MPs for tier |

---

## Decision Tree

```
Start: Meal period detected
    │
    ▼
Calculate hours since prior meal
(or since shift start for first meal)
    │
    ▼
Hours > Max Allowed?
    │
    ├─NO──► No penalty
    │
    └─YES
        │
        ▼
    Calculate excess hours
    (hours - max allowed)
        │
        ▼
    Apply grace period?
    (SAG contracts)
        │
        ├─YES──► Subtract grace minutes
        │
        └─NO───► Use full excess
            │
            ▼
        Still in excess?
            │
            ├─NO──► No penalty
            │
            └─YES
                │
                ▼
            Select rule tier
            (daily vs weekly 1/2/3)
                │
                ▼
            Calculate intervals
            (excess / interval length)
                │
                ▼
            For each interval:
            - Get multiplier
            - Calculate penalty
            - Add to total
                │
                ▼
            Add penalty to timecard
```

---

## Rule Tier Selection

### Daily vs Weekly
```java
if (totalWeeklyMPs >= weeklyTier3Min && totalWeeklyMPs <= weeklyTier3Max) {
    use Weekly Tier 3 (most severe)
} else if (totalWeeklyMPs >= weeklyTier2Min && totalWeeklyMPs <= weeklyTier2Max) {
    use Weekly Tier 2
} else if (totalWeeklyMPs >= weeklyTier1Min && totalWeeklyMPs <= weeklyTier1Max) {
    use Weekly Tier 1
} else {
    use Daily Rule (standard)
}
```

**Example:**
```
Weekly MPs so far: 2
This would be MP #3

Weekly Tier 1: MPs 1-2  ← Not applicable (already have 2)
Weekly Tier 2: MPs 3-4  ← USE THIS
Weekly Tier 3: MPs 5+   ← Not yet

Result: Higher penalty rate than daily
```

---

## Penalty Types

### HOUR-Based
```java
penalty = hourlyRate × numHours × multiplier / 100
```

**Example:**
```
Rate: $25/hour
Num Hours: 1
Multiplier: 150 (1.5X)

Penalty = $25 × 1 × 150 / 100 = $37.50 per interval
```

---

### MIN-Based
```java
penalty = hourlyRate × (numMinutes / 60) × multiplier / 100
```

**Example:**
```
Rate: $25/hour
Num Minutes: 30
Multiplier: 100 (1.0X)

Penalty = $25 × (30/60) × 100 / 100 = $12.50 per interval
```

---

## Grace Period Application

### Standard Grace
```
Excess (hours): 0.1 hours (6 minutes)
Grace Period: 5 minutes

Converted to minutes:
6 minutes - 5 minutes = 1 minute

1 minute < 30 minute interval
Result: No penalty
```

### Wrap Grace (Last Meal)
```
Excess: 0.25 hours (15 minutes)
Wrap Grace: 10 minutes

15 minutes - 10 minutes = 5 minutes
5 minutes < 30 minute interval
Result: No penalty
```

---

## Weekly Progression Example

### Configuration
```
Daily Rule:        1 hour @ 1.0X per 30-min interval
Weekly Tier 1 (MPs 1-2):  1 hour @ 1.5X per 30-min interval
Weekly Tier 2 (MPs 3-4):  1 hour @ 2.0X per 30-min interval
Weekly Tier 3 (MPs 5+):   2 hours @ 2.0X per 30-min interval
```

### Week Progression
```
Monday (MP #1):
- 1 hour late
- Use Weekly Tier 1
- Penalty: 2 intervals × $25 × 1.5 = $75

Tuesday (MP #2):
- 1 hour late
- Still Weekly Tier 1
- Penalty: 2 intervals × $25 × 1.5 = $75

Wednesday (MP #3):
- 1 hour late
- NOW Weekly Tier 2 (escalates)
- Penalty: 2 intervals × $25 × 2.0 = $100

Thursday (MP #4):
- 1 hour late
- Still Weekly Tier 2
- Penalty: 2 intervals × $25 × 2.0 = $100

Friday (MP #5):
- 1 hour late
- NOW Weekly Tier 3 (maximum)
- Penalty: 2 intervals × (2 × $25) × 2.0 = $200

Total Week Penalties: $550
```

---

## NDB (No Daily Bump) Adjustment

### What is NDB?
SAG provision where makeup/wardrobe time reduces meal penalty calculation hours.

### When Applied
```
if (meal == first meal 
    && isNDB == 1 
    && NDB time < cutoff interval) {
    
    adjust hours = hours - NDB time
}
```

### Example
```
Shift start: 7:00 AM
NDB (makeup): 7:00 - 7:30 AM (0.5 hours)
Work start: 7:30 AM
Meal: 1:30 PM
NDB Cutoff: 1.0 hour

Hours calculation:
- Elapsed: 6.5 hours (7:00 AM to 1:30 PM)
- NDB time: 0.5 hours
- NDB time < cutoff? YES (0.5 < 1.0)
- Adjusted: 6.5 - 0.5 = 6.0 hours

Result: No penalty (exactly at 6 hour limit)
```

---

## Debugging Checklist

### Issue: No Penalty When Expected

**Check:**
1. ☐ Hours worked > max allowed hours?
2. ☐ Grace period applied correctly?
3. ☐ NDB adjustment reducing hours?
4. ☐ Meal detail configured (elapsedMaxHours > 0)?
5. ☐ Maximum penalties not reached?

**Debug Code:**
```java
System.out.println("Hours worked: " + hoursSincePriorMeal);
System.out.println("Max allowed: " + mealDetail.getElapsedMaxHours());
System.out.println("Excess: " + excess);
System.out.println("Grace: " + graceMinutes);
System.out.println("Net excess: " + netExcess);
```

---

### Issue: Wrong Penalty Amount

**Check:**
1. ☐ Correct rule tier (daily vs weekly)?
2. ☐ Interval count correct?
3. ☐ Penalty type (HOUR vs MIN)?
4. ☐ Multiplier lookup correct?
5. ☐ Hourly rate correct?

---

### Issue: Too Many Penalties

**Check:**
1. ☐ Maximum meals with penalty setting
2. ☐ Interval calculation (don't create fractional intervals)
3. ☐ Break condition in while loop

---

## Common Scenarios

### Scenario 1: California Standard (No Grace)
```
Law: First meal by end of 5th hour
Employee works: 6 hours before meal
Penalty: 1 hour @ regular rate

Calculation:
Excess = 6.0 - 5.0 = 1.0 hour
Intervals = 1.0 / 1.0 = 1 interval
Penalty = 1 × $25 = $25
```

---

### Scenario 2: SAG with Grace
```
Contract: 6 hours max, 5 minute grace
Employee works: 6 hours 3 minutes before meal
Rate: $30/hour

Calculation:
Excess = 6.05 - 6.0 = 0.05 hours (3 minutes)
Net excess = 3 minutes - 5 minutes grace = -2 minutes
Result: No penalty (within grace)
```

---

### Scenario 3: Multiple Intervals
```
Max: 6 hours
Employee works: 7.5 hours before meal
Interval: 30 minutes
Penalty: 1 hour @ 1.0X
Rate: $25/hour

Calculation:
Excess = 7.5 - 6.0 = 1.5 hours
Intervals = 1.5 / 0.5 = 3 intervals
Penalty = 3 × (1 × $25 × 1.0) = $75
```

---

### Scenario 4: Second Meal
```
Meal 1: 2:00 PM (6 hours from start) - On time
Meal 1 end: 2:30 PM
Meal 2: 9:15 PM (6.75 hours from meal 1 end)
Max: 6 hours from meal 1 end
Interval: 30 minutes
Penalty: 1 hour @ 1.5X
Rate: $25/hour

Calculation:
Excess = 6.75 - 6.0 = 0.75 hours (45 minutes)
Intervals = 0.75 / 0.5 = 1 interval (rounded down)
Penalty = 1 × (1 × $25 × 1.5) = $37.50
```

---

## Testing Quick Reference

### Test Template
```java
// Setup
HtgMpRule mpRule = new HtgMpRule();
mpRule.setIntervalMinutes(30);
mpRule.setGracePeriod(5);
mpRule.setMaximumMealsWithPenalty(3);

HtgMpRuleDetail mealDetail = new HtgMpRuleDetail();
mealDetail.setMealNumber(1);
mealDetail.setIsWeeklyMeal(0);
mealDetail.setElapsedMaxHours(new BigDecimal("6.0"));

// Test data
BigDecimal hoursSincePriorMeal = new BigDecimal("6.5");
int mealsWithPenalties = 0;

// Expected
BigDecimal excess = new BigDecimal("0.5");
int intervals = 1;
BigDecimal expected = new BigDecimal("37.50");
```

---

## Formula Reference Card

### Hours Since Prior Meal
```
For First Meal:
    hours = time now - shift start time
    
For Second Meal:
    hours = time now - meal 1 end time
```

### Excess Calculation
```
Excess = Hours Since Prior Meal - Max Allowed Hours
```

### Grace Period Adjustment
```
Net Excess Minutes = (Excess Hours × 60) - Grace Minutes
Net Excess Hours = Net Excess Minutes / 60
```

### Interval Count
```
Intervals = floor(Net Excess Hours / Interval Hours)
```

### Penalty Amount
```
For HOUR type:
    Amount = Hourly Rate × Num Hours × Multiplier / 100
    
For MIN type:
    Amount = Hourly Rate × (Num Minutes / 60) × Multiplier / 100
```

---

## Common Mistakes to Avoid

### ❌ Don't Do This
```java
// DON'T forget grace period
penalty = excess × rate;
```

### ✅ Do This Instead
```java
// DO apply grace period
netExcess = excess - (gracePeriod / 60.0);
if (netExcess > 0) {
    penalty = netExcess × rate;
}
```

---

### ❌ Don't Do This
```java
// DON'T reset weekly count mid-week
totalWeeklyMPs = 0;
```

### ✅ Do This Instead
```java
// DO check for week change
if (isWeekChanged) {
    totalWeeklyMPs = 0;
} else {
    totalWeeklyMPs = previousWeekTotal;
}
```

---

## Regulatory Quick Reference

### California Labor Code §512
```
Requirements:
- First meal: Before end of 5th hour
- Second meal: Before end of 10th hour
- Duration: At least 30 minutes
- Penalty: One hour of pay per violation
```

### SAG-AFTRA Theatrical
```
Requirements:
- First meal: Within 6 hours of crew call
- Second meal: Within 6 hours of meal 1 end
- Grace: 5 minutes standard, 10 minutes wrap
- Penalty: 1 hour @ prevailing rate per 30-min interval
```

---

## Code Location Reference

```
File: HtgServiceImpl.java
Package: com.capspay.service.htg.impl

Line 1647-2026:  applyMealPenaltyRule()
Line 2027-2300+: calcMealPenalties()
Line 1660-1704:  Weekly MP tracking
Line 1728-1780:  NDB adjustment
Line 2096-2108:  Grace period application
Line 2117-2280:  Interval processing
```

---

## Quick Troubleshooting

| Symptom | Likely Cause | Fix |
|---------|--------------|-----|
| $0 penalty | Within grace period | Check grace settings |
| $0 penalty | NDB reducing hours | Check NDB adjustment logic |
| Wrong amount | Wrong tier selected | Verify weekly MP count |
| Too high penalty | Multiple intervals | Check interval length |
| No second meal penalty | Wrong meal detail | Check meal index selection |
| Penalty every day | Max hours too low | Review contract requirements |

---

## Performance Tips

- Pre-sort daily vs weekly rules (avoid sorting in loop)
- Cache multiplier lookups
- Short-circuit if no excess
- Minimize BigDecimal operations
- Check max penalties early to break loop

---

## Integration with Timecard

### Timecard Display
```
Regular Hours:  8.00 hrs @ various rates = $250.00
Meal Penalty:   --                        =  $37.50
                                   Total = $287.50
```

### Pay Type Code
```
MP = Meal Penalty
MP1 = First Meal Penalty
MP2 = Second Meal Penalty
```

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-04-02 | Initial quick reference created |

---

**Last Updated:** April 2, 2026  
**Document Owner:** Payroll Development Team  
**Review Frequency:** Annually (or when labor laws/contracts change)

