# OT Long Day Rule Calculation - Flow and Architecture Documentation

## Overview
The OT Long Day Rule is a specialized penalty/premium calculation in the CapsPay HTG (Hours to Gross) service that applies additional compensation when employees work exceptionally long shifts. This is common in the entertainment industry where production days can extend well beyond standard hours, triggering union-mandated penalty payments.

## Location
**File:** `HtgServiceImpl.java`  
**Package:** `com.capspay.service.htg.impl`  
**Method:** `checkForLongDayRule(CrewTimeCardHtgDetails, HtgTimecardHeaderDto, HtgTimecardDayDto, List<HtgDayPunchData>, HtgOtRule, HtgCdRule)`  
**Lines:** 618-792

## Purpose
Long Day Rules apply **penalties** (additional payments) when a work day exceeds a threshold number of hours. Unlike regular OT which applies multipliers to hours worked, Long Day penalties are typically:
- **Flat payments** (e.g., one hour's pay per interval over threshold)
- **Guarantee-based** (e.g., full day's guarantee as penalty)
- **Incremental** (applied at intervals, e.g., every 15 minutes over threshold)

---

## Key Concepts

### 1. **Long Day Threshold**
The number of hours after which penalties begin:
- **Common thresholds:** 12, 14, or 16 hours
- **Basis:** Can be elapsed time or work time
- **Example:** Penalties start after 14 elapsed hours

### 2. **Penalty Types**
Different penalty payment methods:
- **HOUR**: Fixed hours of pay at a multiplier
- **GUAR** (Guarantee): Full day's guarantee as penalty
- **Min.Call**: Minimum call hours as penalty
- **NONE**: No penalty (track but don't pay)
- **Prevailing**: Use current OT multiplier

### 3. **Day Type**
Determines penalty increment:
- **HOUR**: Penalty per hour over threshold
- **DAY**: Penalty per full day (usually guarantee)
- **Day/2**: Half day's guarantee as penalty
- **Day/3**: One-third day's guarantee

### 4. **Intervals**
How many times the penalty is applied:
- **Interval length:** Usually 15, 30, or 60 minutes
- **Number of intervals:** How many times the penalty repeats
- **Example:** Every 15 minutes over 14 hours = multiple penalties

### 5. **Replace Hours After Penalty**
Flag determining if worked hours are zeroed out:
- **TRUE (1):** Hours after penalty threshold are removed from regular OT calculation
- **FALSE (0):** Hours count for both penalty AND regular OT
- **Purpose:** Prevents "double dipping" when penalty replaces regular pay

---

## Architecture

### Component Diagram
```
┌────────────────────────────────────────────────────────────┐
│  HTG Service (HtgServiceImpl)                              │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  applyHtgRules()                                           │
│    │                                                        │
│    ├─► Process Time In/Out                                │
│    ├─► Calculate Meal Periods                             │
│    ├─► Apply OT Rules                                     │
│    │                                                        │
│    └─► Check Long Day Rule ◄── FOCUS                      │
│         │                                                   │
│         ├─► Check threshold exceeded                      │
│         ├─► Replace hours (optional)                       │
│         ├─► Calculate overage                             │
│         ├─► Apply penalty intervals                       │
│         └─► Return modified punch list                    │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

### Data Flow Architecture
```
Input: 
  - Punch list (work hours)
  - Long Day Rule config
  - Timecard day data
    │
    ▼
┌─────────────────────────────┐
│  STEP 1: Check Eligibility  │
│  - Long day rule configured?│
│  - Threshold exceeded?      │
│  - (Elapsed OR Work time)   │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 2: Replace Hours      │
│  (Optional)                 │
│  - Zero out hours after     │
│    penalty threshold        │
│  - Prevents double payment  │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 3: Calculate Overage  │
│  - Hours beyond threshold   │
│  - Determine intervals      │
│  - Calculate penalties      │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 4: Apply Penalties    │
│  - For each interval        │
│  - Calculate amount         │
│  - Add to long day amount   │
└──────────┬──────────────────┘
           │
           ▼
Output: Modified punch list + penalty amount
```

---

## Detailed Flow

### Entry Point

**Triggered From:** `applyHtgRules()` method (Lines 492-502)

```java
// Check for long day rule
if (otRule.getOtRuleLongDayId() != null 
    && otRule.getOtRuleLongDayId() > 0 
    && otRule.getLongDayRuleDeatils() != null 
    && !otRule.getLongDayRuleDeatils().isEmpty() 
    && otRule.getLongDayRuleDeatils().get(0).getNumHours().compareTo(BigDecimal.ZERO) > 0) {
    
    HtgLongDayRule longDayRule = otRule.getLongDayRuleDeatils().get(0);
    
    // Check if threshold exceeded
    if ((longDayRule.getIsElapsed() == 1 
         && timecardDay.getElapsedHours().compareTo(longDayRule.getNumHours()) > 0)
        || (longDayRule.getIsElapsed() == 0 
            && htgDetails.getTotalHours().compareTo(longDayRule.getNumHours()) > 0)) {
        
        modifiedPunchList = checkForLongDayRule(
            htgDetails, tch, timecardDay, modifiedPunchList, otRule, cdRule
        );    
    }
}
```

**Eligibility Conditions:**
1. Long day rule is configured (`otRuleLongDayId > 0`)
2. Rule details exist and are populated
3. Threshold hours is set (`numHours > 0`)
4. **EITHER:**
   - Elapsed hours > threshold (if `isElapsed == 1`), OR
   - Work hours > threshold (if `isElapsed == 0`)

---

## Step-by-Step Process Flow

### Step 1: Initialize Variables (Lines 620-640)

```java
HtgLongDayRule longDayRule = otRule.getLongDayRuleDeatils().get(0);
List<HtgDayPunchData> modifiedPunchList = new ArrayList<>();

BigDecimal dayHours;
BigDecimal totalWork = BigDecimal.ZERO;
BigDecimal penaltyStartHours = longDayRule.getNumHours();

// Check if specific penalty start hours are configured
if (longDayRule.getPenaltyHours().compareTo(BigDecimal.ZERO) > 0) {
    penaltyStartHours = longDayRule.getPenaltyHours();
}

// Determine basis: elapsed time or work time
if (longDayRule.getIsElapsed() == 1) {
    dayHours = timecardDay.getElapsedHours();
} else {
    dayHours = htgDetails.getTotalHours(); 
}
```

**Key Variables:**
- `penaltyStartHours`: When penalties begin (may differ from threshold)
- `dayHours`: Total hours for comparison (elapsed or work)
- `totalWork`: Accumulator for work hours

---

### Step 2: Replace Hours After Penalty (Lines 641-662)

**Purpose:** Optionally zero out hours after penalty threshold to prevent paying both penalty AND regular OT.

```java
if (longDayRule.getIsReplaceHoursAfterPenalty() == 1) {
    for (HtgDayPunchData htgDayPunchData : punchList) {
        if (PUNCH_TYPE_WORK.equals(htgDayPunchData.getPunchType()) 
            || PUNCH_TYPE_WORK_MEAL.equals(htgDayPunchData.getPunchType())) {
            
            if (totalWork.compareTo(penaltyStartHours) > 0) {
                // Already past penalty threshold - zero this punch
                htgDayPunchData.setPunchTime(BigDecimal.ZERO);
            } else {
                BigDecimal temp = totalWork.add(htgDayPunchData.getPunchTime());
                
                if (temp.compareTo(penaltyStartHours) > 0) {
                    // Punch crosses penalty threshold - keep only hours up to threshold
                    htgDayPunchData.setPunchTime(
                        penaltyStartHours.subtract(totalWork)
                    );
                }
                modifiedPunchList.add(htgDayPunchData);
            }
            
            totalWork = totalWork.add(htgDayPunchData.getPunchTime());
        } else {
            // Meal periods - keep as-is
            modifiedPunchList.add(htgDayPunchData);
        }
    }
} else {
    // Don't replace hours - use original punch list
    modifiedPunchList = punchList;
}
```

**Example:**
```
Penalty threshold: 14 hours
Work hours: 16 hours
Replace flag: TRUE

Original punches:
- 8 hrs @ 1.0x
- 4 hrs @ 1.5x
- 2 hrs @ 2.0x  ← These hours cross 14hr threshold
- 2 hrs @ 2.5x  ← All these hours after threshold

Modified punches:
- 8 hrs @ 1.0x
- 4 hrs @ 1.5x
- 2 hrs @ 2.0x (kept - up to threshold)
- 0 hrs (zeroed - after threshold)

Result: Employee gets 14 hours normal pay + long day penalty
        (instead of 16 hours normal pay + penalty)
```

---

### Step 3: Calculate Overage and Initialize Penalty Variables (Lines 664-671)

```java
BigDecimal overage = dayHours.subtract(penaltyStartHours);
BigDecimal interval = BigDecimal.ZERO;
BigDecimal time = BigDecimal.ZERO;
BigDecimal increment = BigDecimal.ZERO;
BigDecimal temp = BigDecimal.ZERO;
BigDecimal multiplier = MULTIPLIER_100X;  // 1.0x default
BigDecimal rate = BigDecimal.ZERO;
```

**Overage:** Hours beyond penalty threshold that trigger penalties

**Example:**
```
Day hours: 15.5 hours
Penalty start: 14.0 hours
Overage: 1.5 hours
```

---

### Step 4: Process Each Long Day Rule Detail (Lines 672-788)

Long day rules can have **multiple detail records**, each defining penalties for different intervals beyond the threshold.

```java
for (HtgLongDayRule htgLongDayRule : otRule.getLongDayRuleDeatils()) {
    // Stop if all penalties applied
    if (overage.compareTo(BigDecimal.ZERO) <= 0) {
        break;
    }
    
    // Calculate interval length (convert minutes to hours)
    time = BigDecimal.ZERO;
    interval = new BigDecimal(htgLongDayRule.getMinutesLength())
               .divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
    
    // Process based on day type...
}
```

---

#### 4.1 HOUR-Based Penalties (Lines 681-708)

**Used for:** Hourly penalties (e.g., 1 hour's pay per hour over threshold)

```java
if ("HOUR".equalsIgnoreCase(htgLongDayRule.getDayType())) {
    increment = BigDecimal.ONE;  // 1 hour at a time
    
    // Determine penalty multiplier
    if (htgLongDayRule.getPenaltyType().equalsIgnoreCase(STR_NONE)) {
        multiplier = BigDecimal.ZERO;  // No penalty
        
    } else if (htgLongDayRule.getPenaltyType().endsWith(STR_X)) {
        // Parse multiplier from string like "1.5X" or "2X"
        temp = new BigDecimal(
            htgLongDayRule.getPenaltyType().substring(
                0, htgLongDayRule.getPenaltyType().indexOf(STR_X)
            )
        );
        multiplier = temp.multiply(MULTIPLIER_100X);
        
    } else {
        // "Prevailing Multiplier" - use current OT rate
        for (int i = modifiedPunchList.size() - 1; i >= 0; i--) {
            HtgDayPunchData htgDayPunchData = modifiedPunchList.get(i);
            if (PUNCH_TYPE_WORK.equals(htgDayPunchData.getPunchType()) 
                || PUNCH_TYPE_WORK_MEAL.equals(htgDayPunchData.getPunchType())) {
                multiplier = getCurrentMultiplier(
                    htgDayPunchData.getStartTime(), otRule
                );
                break;
            }
        }
    }
    
    // Determine rate (base pay vs OT rate)
    if (multiplier.compareTo(MULTIPLIER_100X) == 0 
        || (multiplier.compareTo(MULTIPLIER_200X) < 0 
            && timecardDay.getHourlyPayRate().compareTo(timecardDay.getHourlyOtRate()) <= 0)) {
        rate = timecardDay.getHourlyPayRate();
    } else {
        if (timecardDay.getHourlyOtRate().compareTo(BigDecimal.ZERO) != 0) {
            rate = timecardDay.getHourlyOtRate();
        } else {
            rate = timecardDay.getHourlyPayRate();
        }
    }
}
```

---

#### 4.2 DAY-Based Penalties (Lines 709-773)

**Used for:** Full/partial day guarantee as penalty

```java
else {
    // Daily Penalty
    // Get starting multiplier from first work punch
    for (HtgDayPunchData htgDayPunchData : modifiedPunchList) {
        if (PUNCH_TYPE_WORK.equals(htgDayPunchData.getPunchType()) 
            || PUNCH_TYPE_WORK_MEAL.equals(htgDayPunchData.getPunchType())) {
            multiplier = htgDayPunchData.getMultiplier();
            break;
        }
    }
    
    if (htgLongDayRule.getPenaltyType().equalsIgnoreCase(PAY_CODE_GUAR)) {
        // Use guarantee hours
        increment = timecardDay.getGuaranteeHours();
        
        if (increment.compareTo(BigDecimal.ZERO) == 0) {
            increment = tch.getGuaranteeHours();
        }
        
        if (increment.compareTo(BigDecimal.ZERO) == 0) {
            // Error: Can't calculate without guarantee
            tch.getMessageList().add(new MessageDto(1, 
                "Long Day Rule with Day option cannot be applied " +
                "without Guaranteed Hours on " + timecardDay.getGridDate()
            ));
            return modifiedPunchList;
        }
        
        // Determine rate source
        if (StringUtils.isNotBlank(cdRule.getPayRateSource()) 
            && cdRule.getPayRateSource().equalsIgnoreCase("SCALE")) {
            if (timecardDay.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
                rate = timecardDay.getHourlyScaleRate()
                       .divide(increment, 6, RoundingMode.HALF_UP);    
            } else {
                rate = tch.getHourlyScaleRate()
                       .divide(increment, 6, RoundingMode.HALF_UP);    
            }
        } else {
            if (timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0) {
                rate = timecardDay.getPayRate()
                       .divide(increment, 6, RoundingMode.HALF_UP);    
            } else {
                rate = tch.getNegotiationRate()
                       .divide(increment, 6, RoundingMode.HALF_UP);    
            }
        }
        
        // Handle fractional days (Day/2, Day/3, etc.)
        if (htgLongDayRule.getDayType().startsWith("Day/")) {
            rate = rate.divide(
                new BigDecimal(htgLongDayRule.getDayType().substring(4, 5)), 
                4, RoundingMode.HALF_UP
            );
        }
        
        // Add bump/adjustment
        rate = rate.add(timecardDay.getBump());    
        
    } else if (htgLongDayRule.getPenaltyType().equalsIgnoreCase(STR_NONE)) {
        multiplier = BigDecimal.ZERO;
        
    } else {
        // Assume Min. Call
        if (timecardDay.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
            increment = timecardDay.getMinimumCallHours();
        } else {
            increment = htgDetails.getMinimumCallHours();
        }
    }
}
```

---

### Step 5: Apply Interval-Based Penalties (Lines 775-788)

```java
// Calculate total penalty time based on intervals
for (int k = 0; k < htgLongDayRule.getIntervals(); k++) {
    if (overage.compareTo(BigDecimal.ZERO) <= 0) {
        break;  // No more overage to penalize
    }
    
    time = time.add(increment);  // Add penalty increment
    overage = overage.subtract(interval);  // Reduce remaining overage
}

// Calculate final penalty amount
if (time.compareTo(BigDecimal.ZERO) > 0 
    && rate.compareTo(BigDecimal.ZERO) > 0 
    && multiplier.compareTo(BigDecimal.ZERO) > 0) {
    
    rate = rate.multiply(
        multiplier.multiply(time).divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP)
    );
    
    // Add to long day amount
    timecardDay.setLongDayAmount(
        timecardDay.getLongDayAmount().add(rate.setScale(2, RoundingMode.HALF_UP))
    );
}
```

**Example:**
```
Overage: 1.5 hours (90 minutes)
Interval length: 15 minutes
Number of intervals: 6
Increment: 1 hour per interval
Multiplier: 1.5x
Base rate: $25/hour

Calculation:
- 6 intervals × 15 minutes = 90 minutes consumed
- 6 intervals × 1 hour penalty = 6 hours of penalty time
- Penalty = $25 × 1.5 × 6 = $225

Employee receives $225 long day penalty
```

---

## Key Data Structures

### HtgLongDayRule
```java
public class HtgLongDayRule {
    // Threshold configuration
    private BigDecimal numHours;              // Threshold hours (e.g., 14.0)
    private int isElapsed;                    // 1 = elapsed time, 0 = work time
    private BigDecimal penaltyHours;          // When penalties start (may differ from numHours)
    
    // Penalty behavior
    private int isIncludeTravel;              // Include travel in threshold calculation
    private int isReplaceHoursAfterPenalty;   // 1 = zero out hours after threshold
    
    // Penalty calculation
    private int intervals;                    // How many penalty periods
    private int minutesLength;                // Length of each interval (e.g., 15, 30, 60)
    private String dayType;                   // "HOUR", "DAY", "Day/2", "Day/3"
    private String penaltyType;               // "GUAR", "1.5X", "2X", "NONE", "Prevailing"
}
```

---

## Calculation Examples

### Example 1: HOUR-Based Penalty (Simple)

**Configuration:**
- Threshold: 12 hours (elapsed)
- Penalty starts: 12 hours
- Replace hours: NO
- Day type: HOUR
- Penalty type: 1.5X
- Intervals: 999 (unlimited)
- Interval length: 60 minutes

**Scenario:**
- Employee works 14 hours
- Base rate: $20/hour

**Calculation:**
```
Overage = 14 - 12 = 2 hours
Intervals needed = 2 hours / 1 hour = 2 intervals
Penalty time = 2 intervals × 1 hour = 2 hours
Penalty amount = $20 × 1.5 × 2 = $60

Employee receives:
- Regular pay for 14 hours (through normal OT calculation)
- Plus $60 long day penalty
```

---

### Example 2: DAY-Based Penalty (Guarantee)

**Configuration:**
- Threshold: 14 hours (elapsed)
- Penalty starts: 14 hours
- Replace hours: YES
- Day type: DAY
- Penalty type: GUAR (guarantee)
- Intervals: 4
- Interval length: 15 minutes
- Day guarantee: 10 hours
- Daily rate: $300

**Scenario:**
- Employee works 15 hours
- Overage: 1 hour (60 minutes)

**Calculation:**
```
Overage = 15 - 14 = 1 hour (60 minutes)
Interval length = 15 minutes
Intervals triggered = 60 / 15 = 4 intervals

Each interval penalty = Full day's guarantee = $300
Total penalty = 4 intervals × $300 = $1,200

Hours replacement:
- Original: 15 hours
- Kept: 14 hours (up to threshold)
- Removed: 1 hour (after threshold)

Employee receives:
- Pay for 14 hours (normal rates through OT grid)
- Plus $1,200 long day penalty (4 guarantee days)
```

---

### Example 3: Fractional Day Penalty (Day/2)

**Configuration:**
- Threshold: 16 hours
- Penalty starts: 16 hours
- Replace hours: NO
- Day type: Day/2 (half day)
- Penalty type: GUAR
- Intervals: 2
- Interval length: 30 minutes
- Day guarantee: 10 hours @ $30/hour = $300/day

**Scenario:**
- Employee works 17 hours
- Overage: 1 hour

**Calculation:**
```
Overage = 17 - 16 = 1 hour (60 minutes)
Interval length = 30 minutes
Intervals triggered = 60 / 30 = 2 intervals

Each interval penalty = $300 / 2 = $150 (half day)
Total penalty = 2 intervals × $150 = $300

Employee receives:
- Pay for 17 hours (normal OT rates)
- Plus $300 long day penalty (2 half-days)
```

---

### Example 4: Every 15 Minutes Penalty

**Configuration:**
- Threshold: 14 hours
- Penalty type: 2X (double time)
- Intervals: 999 (many)
- Interval length: 15 minutes
- Base rate: $25/hour

**Scenario:**
- Employee works 14 hours 45 minutes
- Overage: 45 minutes

**Calculation:**
```
Overage = 0.75 hours (45 minutes)
Interval length = 0.25 hours (15 minutes)
Intervals triggered = 45 / 15 = 3 intervals

Each interval penalty = 1 hour × $25 × 2.0 = $50
Total penalty = 3 intervals × $50 = $150

Employee receives:
- Pay for 14.75 hours (normal OT)
- Plus $150 long day penalty (3 × $50)
```

---

## Business Rules

### 1. **Threshold Basis**
- **Elapsed time** (`isElapsed == 1`): Clock-in to clock-out including meals
- **Work time** (`isElapsed == 0`): Actual work hours excluding meals
- **Purpose:** Different contracts use different bases

### 2. **Replace Hours Logic**
- **Replace ON:** Hours after threshold don't count for normal OT
- **Replace OFF:** Hours count for both normal OT and penalty
- **Common usage:** Replace ON prevents "double dipping"

### 3. **Penalty Start vs Threshold**
- **Threshold (`numHours`):** When rule is eligible to trigger
- **Penalty start (`penaltyHours`):** When penalties actually begin
- **Use case:** Rule applies at 12 hrs, but penalties start at 14 hrs

### 4. **Interval-Based Penalties**
- Penalties accumulate per interval
- Common intervals: 15 min, 30 min, 60 min
- Each interval can trigger full penalty amount
- **Example:** 4 intervals @ $100 each = $400 total

### 5. **Day Type Options**
| Day Type | Increment | Use Case |
|----------|-----------|----------|
| **HOUR** | 1 hour | Hourly penalties |
| **DAY** | Full guarantee | Full day penalty per interval |
| **Day/2** | Half guarantee | Half day per interval |
| **Day/3** | Third guarantee | Third day per interval |

### 6. **Penalty Type Options**
| Penalty Type | Meaning | Example |
|--------------|---------|---------|
| **1.5X** | Time and a half | $20/hr → $30/hr penalty |
| **2X** | Double time | $20/hr → $40/hr penalty |
| **GUAR** | Full guarantee | $300/day penalty |
| **Prevailing** | Current OT multiplier | Use existing rate |
| **NONE** | No penalty | Track but don't pay |

---

## Common Configurations

### Configuration 1: SAG Feature Film
```
Threshold: 14 hours (elapsed)
Penalty Type: GUAR (full day)
Intervals: Every 15 minutes
Replace Hours: YES

After 14 hours:
- Every 15 minutes = 1 full day's pay penalty
- Regular hours stop at 14
```

---

### Configuration 2: DGA Director
```
Threshold: 16 hours (elapsed)  
Penalty Type: Day/2 (half day)
Intervals: Every 30 minutes
Replace Hours: NO

After 16 hours:
- Every 30 minutes = half day's pay
- Regular hours continue normally
```

---

### Configuration 3: IATSE Local 600
```
Threshold: 14 hours (elapsed)
Penalty Type: 2X
Intervals: Every hour
Replace Hours: NO

After 14 hours:
- Every hour = 1 hour @ 2X rate
- Regular OT continues
```

---

## Integration Points

### Upstream
1. **applyHtgRules()** - Triggers long day check
2. **Timecard data** - Elapsed hours, work hours
3. **OT rules** - Contains long day rule configuration
4. **Employee contract** - Determines which rule applies

### Downstream
1. **Gross calculation** - Long day amount added to total gross
2. **Payroll** - Long day penalty appears on paycheck
3. **Reporting** - Long day penalties reported separately
4. **Union reporting** - Track long day occurrences for compliance

---

## Error Handling

### Validation Checks
```java
// Missing guarantee hours for DAY-based penalty
if (increment.compareTo(BigDecimal.ZERO) == 0) {
    tch.getMessageList().add(new MessageDto(1, 
        "Long Day Rule with Day option cannot be applied " +
        "without Guaranteed Hours on " + timecardDay.getGridDate()
    ));
    return modifiedPunchList;
}
```

### Common Issues
1. **Missing guarantee:** DAY penalty requires guarantee hours
2. **Negative overage:** Rule shouldn't trigger (handled by early check)
3. **Invalid interval:** Would cause division by zero (should validate config)
4. **Missing rate:** Would result in $0 penalty (should validate)

---

## Testing Scenarios

### Test Case 1: Simple HOUR Penalty
```
Input: 15 hours worked, 12 hour threshold, 1.5X penalty, hourly
Expected: 3 hours × base rate × 1.5 = penalty amount
```

### Test Case 2: DAY Penalty with Replace
```
Input: 15 hours worked, 14 hour threshold, GUAR penalty, replace ON
Expected: 14 hours normal pay + guarantee day penalty
```

### Test Case 3: Multiple Intervals
```
Input: 14:45 worked, 14:00 threshold, 15-min intervals, 3 intervals triggered
Expected: 3 × penalty increment
```

### Test Case 4: Fractional Day
```
Input: 16:30 worked, 16:00 threshold, Day/2 penalty
Expected: Half-day guarantee as penalty
```

### Test Case 5: Just Under Threshold
```
Input: 13:59 worked, 14:00 threshold
Expected: No long day penalty
```

### Test Case 6: Exactly on Threshold
```
Input: 14:00 worked, 14:00 threshold
Expected: No penalty (must exceed threshold)
```

---

## Common Issues and Troubleshooting

### Issue 1: Penalty Not Calculating
**Check:**
- [ ] Long day rule configured for this OT rule
- [ ] Threshold hours set correctly
- [ ] Day hours exceed threshold
- [ ] Elapsed vs work time setting
- [ ] Penalty type not set to "NONE"

### Issue 2: Wrong Penalty Amount
**Check:**
- [ ] Interval length correct
- [ ] Number of intervals correct
- [ ] Multiplier or guarantee amount
- [ ] Rate source (scale vs negotiated)
- [ ] Bump amount included

### Issue 3: Hours Not Replaced
**Check:**
- [ ] `isReplaceHoursAfterPenalty` flag
- [ ] Punch list modification logic
- [ ] Work hours vs meal hours distinction

### Issue 4: Missing Guarantee Error
**Symptom:** Error message about missing guarantee
**Solution:** Ensure guarantee hours are set for DAY-based penalties

---

## Regulatory Compliance

### Union Contracts
- **SAG-AFTRA:** Specific long day penalties in theatrical agreements
- **DGA:** Director's guild long day provisions
- **IATSE:** Various local agreements with long day rules
- **Teamsters:** Driver rest period violations trigger penalties

### Labor Laws
- **Rest periods:** Long days may violate minimum rest requirements
- **Penalties:** Designed to discourage excessively long shifts
- **Safety:** Prevents fatigue-related accidents
- **Audit requirements:** Must track and report long day occurrences

---

## Summary

The Long Day Rule calculation provides critical penalty payments for exceptionally long work days in the entertainment industry. Key features:

1. **Threshold-based** triggering when hours exceed limit
2. **Interval-based** penalties accumulating over time
3. **Flexible penalty types** (hourly, guarantee-based, multiplier-based)
4. **Replace hours option** to prevent double payment
5. **Multiple penalty tiers** for progressive escalation

The system ensures compliance with union contracts while protecting worker welfare through financial disincentives for excessively long shifts.

---

**Version:** 1.0  
**Last Updated:** April 2, 2026  
**Document Owner:** Payroll Development Team

