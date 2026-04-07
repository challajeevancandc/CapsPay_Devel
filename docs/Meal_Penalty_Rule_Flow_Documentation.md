# Meal Penalty Rule Calculation - Flow and Architecture Documentation

## Overview
The Meal Penalty Rule (MP Rule) is a critical compliance feature in the CapsPay HTG (Hours to Gross) service that calculates penalty payments when meal periods are delayed, missed, or interrupted according to union contracts and labor laws. These penalties ensure worker welfare by financially discouraging the practice of skipping or delaying legally mandated meal breaks.

## Location
**File:** `HtgServiceImpl.java`  
**Package:** `com.capspay.service.htg.impl`  
**Main Method:** `applyMealPenaltyRule(HtgTimecardHeaderDto, HtgMpRule, HtgOtRule, List<HtgDayPunchData>, HtgTimecardDayDto, CrewTimeCardHtgDetails)`  
**Penalty Calculation:** `calcMealPenalties(HtgTimecardHeaderDto, HtgMpRule, HtgOtRule, int, HtgTimecardDayDto, BigDecimal, int, int, BigDecimal, int, CrewTimeCardHtgDetails)`  
**Lines:** 1647-2026 (applyMealPenaltyRule), 2027-2300+ (calcMealPenalties)

## Purpose
Meal Penalty Rules enforce legally mandated meal break requirements by:
- **Detecting** when meal breaks are taken too late
- **Calculating** penalties based on how late the meal occurred
- **Tracking** multiple meals per day and per week
- **Applying** progressive penalties for repeated violations
- **Ensuring** compliance with California labor laws and union contracts

---

## Key Concepts

### 1. **Meal Period**
A required unpaid break for meals during a work shift:
- **Duration:** Typically 30 or 60 minutes
- **Timing:** Must occur within specific hours from start of work
- **Compensation:** Unpaid (unless working through meal)
- **Legal requirement:** California Labor Code Section 512

### 2. **Meal Penalty**
Payment owed when a meal period is:
- **Delayed:** Taken too late (e.g., after 6 hours instead of 5)
- **Missed:** Not taken at all
- **Interrupted:** Employee works through meal break
- **Shortened:** Less than required duration

### 3. **Elapsed Hours**
Time since the last meal or start of work:
- **First meal:** Hours since shift start (or crew call)
- **Second meal:** Hours since end of first meal
- **Maximum allowed:** Defined by MP rule (typically 6 hours)

### 4. **Intervals**
Time increments for calculating penalties:
- **Interval length:** 15, 30, or 60 minutes
- **Interval 1:** First interval after violation
- **Interval 2:** Subsequent intervals (may have different rate)
- **Progressive:** Penalties often increase with each interval

### 5. **Grace Period**
Allowable time before penalties apply:
- **Standard grace:** 5-10 minutes past max hours
- **Wrap grace:** May differ for last meal of day
- **Purpose:** Prevents technical violations for minor delays

### 6. **Weekly Meal Penalties**
Accumulative penalties across a week:
- **Track total weekly MPs:** Count of meal penalties in week
- **Different rates:** May apply different rules after X penalties
- **Progressive enforcement:** Penalties increase after multiple violations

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
│    ├─► Calculate Time Punches                             │
│    ├─► Apply OT Rules                                     │
│    │                                                        │
│    └─► applyMealPenaltyRule()  ◄── FOCUS                  │
│         │                                                   │
│         ├─► Track running hours                           │
│         ├─► Detect meal periods                           │
│         ├─► Calculate hours since last meal               │
│         ├─► Check against max allowed hours               │
│         │                                                   │
│         └─► calcMealPenalties() ◄── CORE LOGIC            │
│             │                                               │
│             ├─► Determine applicable rule (daily/weekly)  │
│             ├─► Calculate excess hours                    │
│             ├─► Apply grace period                        │
│             ├─► Process intervals                         │
│             ├─► Calculate penalty amount                  │
│             └─► Apply multipliers                         │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

### Data Flow Architecture
```
Input: 
  - Day punch list (work/meal periods)
  - MP Rule configuration
  - OT Rule (for multipliers)
    │
    ▼
┌─────────────────────────────┐
│  STEP 1: Track Work Hours   │
│  - Accumulate hours worked  │
│  - Track running total      │
│  - Identify meal periods    │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 2: Detect Violations  │
│  - Hours since prior meal   │
│  - Compare to max allowed   │
│  - Calculate excess hours   │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 3: Apply Grace Period │
│  - Subtract grace minutes   │
│  - Check if still in excess │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 4: Calculate Penalties│
│  - Select rule (daily/weekly)│
│  - Process each interval    │
│  - Apply multipliers        │
│  - Sum total penalty        │
└──────────┬──────────────────┘
           │
           ▼
Output: Penalty amount added to timecard
```

---

## Detailed Flow

### Entry Point: applyMealPenaltyRule()

```java
private void applyMealPenaltyRule(
    HtgTimecardHeaderDto tch, 
    HtgMpRule mpRule, 
    HtgOtRule otRule, 
    List<HtgDayPunchData> dayPunchDataList, 
    HtgTimecardDayDto tcd, 
    CrewTimeCardHtgDetails crewTimeCardHtgDetails
)
```

**Parameters:**
- `tch`: Timecard header with week-level data
- `mpRule`: Meal period rule configuration
- `otRule`: OT rule (for multiplier lookup)
- `dayPunchDataList`: List of work/meal punches for the day
- `tcd`: Specific day's timecard data
- `crewTimeCardHtgDetails`: HTG calculation details

---

## Step-by-Step Process Flow

### Step 1: Initialize Tracking Variables (Lines 1660-1704)

```java
BigDecimal runningTotal = BigDecimal.ZERO;         // Total work time
BigDecimal hoursSincePriorMeal = BigDecimal.ZERO;  // Time since last meal
int totalMeals = 0;                                // Count of meals
int mealsWithPenalties = 0;                        // Count with penalties
int totalWeeklyMPs = tch.getTotalWeeklyMPs();      // Weekly MP count
```

**Weekly Meal Penalty Tracking:**
- Resets at start of new week
- Tracks consecutive day changes
- Retrieves prior week's MP count if mid-week timecard

```java
// Detect week change
if (isWeekChanged == 0 && tch.getTimecardDayList().indexOf(tcd) > 0 
    && (tcd.getGridConsecutiveDay() 
        - tch.getTimecardDayList().get(tch.getTimecardDayList().indexOf(tcd)-1)
          .getGridConsecutiveDay() < 0)) {
    totalWeeklyMPs = 0;  // Reset for new week
    isWeekChanged = 1;
}
```

---

### Step 2: Iterate Through Punches (Lines 1711-1855)

For each punch in the day:

```java
for (HtgDayPunchData punchData : dayPunchDataList) {
    
    // Accumulate work time (non-meal punches)
    if (!PUNCH_TYPE_MEAL.equalsIgnoreCase(punchData.getPunchType())) {
        runningTotal = runningTotal.add(
            punchData.getEndTime().subtract(punchData.getStartTime())
        );
    }
    
    // Process meal periods
    if (PUNCH_TYPE_WORK_MEAL.equalsIgnoreCase(punchData.getPunchType()) 
        || PUNCH_TYPE_MEAL.equalsIgnoreCase(punchData.getPunchType())) {
        
        // Determine meal detail (first or second meal)
        if (totalMeals == 0 || mpRule.getIsMeal2SameAsMeal1() == 1) {
            mealDetailIndex = 0;  // First meal rule
        } else {
            mealDetailIndex = 1;  // Second meal rule
        }
        
        totalMeals++;
        mealDetail = mpRule.getMealDetailList().get(mealDetailIndex);
        
        // Calculate penalty if applicable
        // ...
    }
}
```

---

### Step 3: NDB (No Daily Bump) Adjustment (Lines 1728-1780)

**NDB (No Daily Bump):** Special SAG provision where makeup/wardrobe time reduces meal penalty hours.

```java
if (totalMeals == 1 && tcd.getIsNdb() == 1) {
    // Check if employee starts after NDB
    if (!(tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0 
          && tcd.getNdbTimeIn().compareTo(tcd.getTimeIn()) < 0)) {
        
        // Check cutoff interval
        if (tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) == 0
            || mpRule.getNdbCutoffInterval().compareTo(BigDecimal.ZERO) == 0
            || tcd.getNdbTimeOut().subtract(tcd.getTimeIn())
               .compareTo(mpRule.getNdbCutoffInterval()) < 0) {
            
            if (tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0) {
                // Reduce hours since prior meal by NDB time
                temp = tcd.getNdbTimeIn().subtract(tcd.getTimeIn());
                hoursSincePriorMeal = hoursSincePriorMeal.subtract(temp);
                runningTotal = runningTotal.subtract(temp);
            }
        }
    }
}
```

---

### Step 4: Check for Meal Penalty (Lines 1820-1855)

```java
// Calculate hours since prior meal
hoursSincePriorMeal = runningTotal.subtract(totalMealTime);

// Check if exceeded max hours
if (hoursSincePriorMeal.compareTo(mealDetail.getElapsedMaxHours()) > 0) {
    
    // Call penalty calculation
    mealsWithPenalties = calcMealPenalties(
        tch, mpRule, otRule, mealDetailIndex, tcd, 
        hoursSincePriorMeal, mealsWithPenalties, 
        mealNumber, runningTotal, isSecondHalfMP, 
        crewTimeCardHtgDetails
    );
    
    // Update weekly count
    totalWeeklyMPs++;
    tch.setTotalWeeklyMPs(totalWeeklyMPs);
}
```

---

## Core Logic: calcMealPenalties() Method

### Step 1: Determine Applicable Rule (Lines 2032-2071)

**Three types of rules:**
1. **Daily rules** - Standard meal penalty rules
2. **Weekly Meal 1** - After X weekly penalties
3. **Weekly Meal 2** - After Y weekly penalties
4. **Weekly Meal 3** - After Z weekly penalties

```java
// Filter daily vs weekly rules
List<HtgMpRuleDetail> dailyRuleDetails = mpRule.getMealDetailList()
    .stream()
    .filter(e -> e.getIsWeeklyMeal() == 0)
    .collect(Collectors.toList());

List<HtgMpRuleDetail> weeklyRuleDetails = mpRule.getMealDetailList()
    .stream()
    .filter(e -> e.getIsWeeklyMeal() == 1)
    .collect(Collectors.toList());

BigDecimal weeklyMps = new BigDecimal(totalWeeklyMPs + 1);

// Select appropriate rule based on weekly MP count
if (weeklyMps.compareTo(weeklyRuleDetails.get(2).getElapsedMinMPs()) >= 0
    && weeklyMps.compareTo(weeklyRuleDetails.get(2).getElapsedMaxMPs()) <= 0) {
    mealDetail = weeklyRuleDetails.get(2);  // Third tier weekly
} else if (weeklyMps.compareTo(weeklyRuleDetails.get(1).getElapsedMinMPs()) >= 0
    && weeklyMps.compareTo(weeklyRuleDetails.get(1).getElapsedMaxMPs()) <= 0) {
    mealDetail = weeklyRuleDetails.get(1);  // Second tier weekly
} else if (weeklyMps.compareTo(weeklyRuleDetails.get(0).getElapsedMinMPs()) >= 0
    && weeklyMps.compareTo(weeklyRuleDetails.get(0).getElapsedMaxMPs()) <= 0) {
    mealDetail = weeklyRuleDetails.get(0);  // First tier weekly
} else {
    mealDetail = dailyRuleDetails.get(mealDetailIndex);  // Daily rule
}
```

---

### Step 2: Check Maximum Penalties (Lines 2079-2082)

```java
// Check if max penalty limit reached
if (mealDetail.getElapsedMaxHours().compareTo(BigDecimal.ZERO) <= 0 
    || (mpRule.getMaximumMealsWithPenalty() > 0 
        && mealsWithPenalties >= mpRule.getMaximumMealsWithPenalty())) {
    return mealsWithPenalties;  // No more penalties
}
```

---

### Step 3: Calculate Excess Hours (Lines 2073-2108)

```java
// Calculate how late the meal was
BigDecimal excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours());

// Get interval configuration
BigDecimal interval = new BigDecimal(mpRule.getIntervalMinutes())
                      .divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);

// Apply grace period (SAG contracts)
if (tch.getTimecardType().equals("1DSAG")) {
    int graceMinutes = 0;
    
    if (isSecondHalfMP == 1 && tcd.getIsApplyWrapPeriod() == 1) {
        graceMinutes = mpRule.getWrapGracePeriod();  // Wrap grace
    } else if (isSecondHalfMP == 0 && tcd.getIsApplyGracePeriod1() == 1) {
        graceMinutes = mpRule.getGracePeriod();  // Standard grace
    }
    
    int invadedMinutes = DateUtil.convertTenthOfHourToMinutes(excess);
    int totalInvadedMinutes = invadedMinutes - graceMinutes;
    excess = DateUtil.convertTenthOfMinutesToHours(totalInvadedMinutes);
}
```

---

### Step 4: Process Intervals and Calculate Penalties (Lines 2117-2280)

**Main penalty calculation loop:**

```java
while (excess.compareTo(BigDecimal.ZERO) > 0) {
    
    // Check if need to switch to weekly rule tier
    if (!weeklyRuleDetails.isEmpty()) {
        // Logic to switch to higher tier weekly rules...
    }
    
    // Get interval details
    HtgMpRuleDetailIntervals intervalDetail = intervalList.get(k);
    
    // Determine which interval type to use
    BigDecimal currentInterval = interval;  // Default to interval 1
    if (intervalDetail.getIsInterval2() == 1) {
        currentInterval = interval2;  // Use interval 2
    }
    
    // Calculate penalty for this interval
    if (excess.compareTo(currentInterval) >= 0) {
        
        // Determine multiplier
        currentMultiplier = getCurrentMultiplier(currentTime, otRule);
        
        // Calculate penalty amount based on penalty type
        if ("HOUR".equalsIgnoreCase(intervalDetail.getPenaltyType())) {
            // Hour-based penalty
            mpAmount = mpAmount.add(
                tcd.getHourlyPayRate()
                   .multiply(new BigDecimal(intervalDetail.getNumHours()))
                   .multiply(currentMultiplier)
                   .divide(MULTIPLIER_100X, 2, RoundingMode.HALF_UP)
            );
            
        } else if ("MIN".equalsIgnoreCase(intervalDetail.getPenaltyType())) {
            // Minute-based penalty
            mpAmount = mpAmount.add(
                tcd.getHourlyPayRate()
                   .multiply(new BigDecimal(intervalDetail.getNumMinutes()))
                   .divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)
                   .multiply(currentMultiplier)
                   .divide(MULTIPLIER_100X, 2, RoundingMode.HALF_UP)
            );
        }
        
        // Move to next interval
        excess = excess.subtract(currentInterval);
        currentTime = currentTime.add(currentInterval);
        
        // Advance interval index
        if (k < intervalList.size() - 1) {
            k++;
        }
        
        mealsWithPenalties++;
        elaspedMealPenalties++;
        
        // Check max penalties
        if (mpRule.getMaximumMealsWithPenalty() > 0 
            && mealsWithPenalties >= mpRule.getMaximumMealsWithPenalty()) {
            break;
        }
    } else {
        break;  // No more excess time
    }
}
```

---

### Step 5: Add Penalty to Timecard (Lines 2270-2290)

```java
// Store penalty amount
tcd.setMealPenaltyAmount(
    tcd.getMealPenaltyAmount().add(mpAmount.setScale(2, RoundingMode.HALF_UP))
);

// Create timecard gross entry for penalty
if (mpAmount.compareTo(BigDecimal.ZERO) > 0) {
    TimecardGrossDto tcg = new TimecardGrossDto();
    tcg.setPayTypeCode("MP");  // Meal Penalty
    tcg.setMp1Units(meal1UsedInterals);
    tcg.setMp2Units(meal2UsedInterals);
    tcg.setHours(BigDecimal.ZERO);
    tcg.setMultiplier(MULTIPLIER_100X);
    tcg.setCalcPayRate(mpAmount);
    tcg.setGross(mpAmount);
    tcg.setHourlyPayRate(tcd.getHourlyPayRate());
    
    tcd.getTimecardGrossList().add(tcg);
    tcd.setTotalGross(tcd.getTotalGross().add(mpAmount));
}
```

---

## Key Data Structures

### HtgMpRule
```java
public class HtgMpRule {
    // Rule identification
    private int mpRuleHeaderId;
    private int mpRuleDetailId;
    private String ruleName;
    
    // Interval configuration
    private int intervalMinutes;        // First interval length (e.g., 30 min)
    private int intervalMinutes2;       // Second interval length (e.g., 60 min)
    
    // Meal configuration
    private int isMeal2SameAsMeal1;     // Use same rule for both meals
    private int maximumMealsWithPenalty; // Cap on penalties per day
    
    // Grace periods (SAG)
    private int gracePeriod;            // Standard grace (e.g., 5 min)
    private int wrapGracePeriod;        // Wrap grace (e.g., 10 min)
    
    // NDB configuration
    private BigDecimal ndbCutoffInterval;  // NDB cutoff hours
    
    // Rule details
    private List<HtgMpRuleDetail> mealDetailList;  // Meal 1, Meal 2, Weekly tiers
}
```

### HtgMpRuleDetail
```java
public class HtgMpRuleDetail {
    // Identification
    private int mealNumber;             // 1, 2, 3, etc.
    private int isWeeklyMeal;           // 0 = daily, 1 = weekly tier
    
    // Timing constraints
    private BigDecimal elapsedMaxHours;  // Max hours before penalty (e.g., 6.0)
    private BigDecimal elapsedMinHours;  // Min hours for this rule
    
    // Weekly tier thresholds
    private BigDecimal elapsedMinMPs;    // Min weekly MPs for this tier (e.g., 1)
    private BigDecimal elapsedMaxMPs;    // Max weekly MPs for this tier (e.g., 3)
    
    // Penalty intervals
    private List<HtgMpRuleDetailIntervals> intervalList;
}
```

### HtgMpRuleDetailIntervals
```java
public class HtgMpRuleDetailIntervals {
    // Interval configuration
    private int isInterval2;            // 0 = use interval1, 1 = use interval2
    
    // Penalty calculation
    private String penaltyType;         // "HOUR" or "MIN"
    private int numHours;               // Hours of pay if HOUR type
    private int numMinutes;             // Minutes of pay if MIN type
}
```

---

## Calculation Examples

### Example 1: Simple Late First Meal (California Law)

**Configuration:**
- Max hours before meal 1: 5 hours
- Grace period: 0 minutes
- Interval: 30 minutes
- Penalty: 1 hour per interval @ prevailing rate

**Scenario:**
- Employee starts: 8:00 AM
- First meal: 2:00 PM (6 hours worked)
- Base rate: $25/hour
- Current multiplier: 1.5X

**Calculation:**
```
Hours before meal = 6.0 hours
Max allowed = 5.0 hours
Excess = 6.0 - 5.0 = 1.0 hour
Intervals = 1.0 hour / 0.5 hour = 2 intervals

Interval 1: 1 hour × $25 × 1.5 = $37.50
Interval 2: 1 hour × $25 × 1.5 = $37.50

Total penalty = $75.00
```

---

### Example 2: SAG Contract with Grace Period

**Configuration:**
- Max hours before meal 1: 6 hours
- Grace period: 5 minutes
- Interval: 30 minutes
- Penalty: 1 hour per interval @ 1.0X

**Scenario:**
- Employee starts: 7:00 AM
- First meal: 1:12 PM (6 hours 12 minutes)
- Base rate: $30/hour

**Calculation:**
```
Hours before meal = 6.2 hours (6 hrs 12 min)
Max allowed = 6.0 hours
Gross excess = 6.2 - 6.0 = 0.2 hours (12 minutes)

Apply grace period:
12 minutes - 5 minutes grace = 7 minutes excess

Intervals = 7 minutes / 30 minutes = 0 intervals
(7 minutes < 30 minutes, so no penalty applies)

Total penalty = $0
```

---

### Example 3: Weekly Meal Penalty Progression

**Configuration:**
- Daily rule: 1 hour @ 1.0X per 30-min interval
- Weekly tier 1 (MPs 1-2): 1 hour @ 1.5X per 30-min interval
- Weekly tier 2 (MPs 3-4): 1 hour @ 2.0X per 30-min interval
- Weekly tier 3 (MPs 5+): 2 hours @ 2.0X per 30-min interval

**Scenario:**
- This is 3rd meal penalty of the week
- Excess: 1 hour (30 minutes late)
- Base rate: $25/hour

**Calculation:**
```
Weekly MPs so far: 2
This would be MP #3
Tier: Weekly tier 2 (MPs 3-4)

Intervals = 1.0 hour / 0.5 hour = 2 intervals

Interval 1: 1 hour × $25 × 2.0 = $50
Interval 2: 1 hour × $25 × 2.0 = $50

Total penalty = $100
(More than daily rule $25 × 2 = $50)
```

---

### Example 4: Second Meal Penalty

**Configuration:**
- Meal 1 max: 6 hours
- Meal 2 max: 6 hours (from end of meal 1)
- Interval: 30 minutes
- Penalty: 1 hour per interval

**Scenario:**
- Start: 8:00 AM
- Meal 1: 2:00-2:30 PM (on time, 6 hours)
- Meal 2: 9:00 PM (6.5 hours after meal 1 ended)
- Base rate: $25/hour

**Calculation:**
```
Hours since meal 1 ended = 6.5 hours
Max allowed = 6.0 hours
Excess = 6.5 - 6.0 = 0.5 hours (30 minutes)

Intervals = 0.5 / 0.5 = 1 interval

Penalty = 1 hour × $25 × 1.0 = $25

Total penalty = $25
```

---

## Business Rules

### 1. **California Labor Code Requirements**
- **First meal:** Must be provided before the end of 5 hours of work
- **Second meal:** Must be provided before the end of 10 hours of work
- **Penalty:** One hour of pay at regular rate for each violation
- **Waiver:** Can be waived if shift < 6 hours (first meal)

### 2. **Union Contract Variations**
- **SAG-AFTRA:** 6 hours maximum with grace periods
- **DGA:** Similar to SAG with variations
- **IATSE:** May have shorter max hours (5-5.5 hours)
- **Grace periods:** 5-10 minutes common in union contracts

### 3. **Progressive Penalties**
- **Daily:** Standard penalty per interval
- **Weekly tiers:** Increase after multiple violations
- **Purpose:** Discourage repeated violations
- **Reset:** Weekly count resets at start of new week

### 4. **Interval-Based Calculation**
- **First interval:** Often 30 minutes
- **Second interval:** May be longer (60 minutes)
- **Progressive:** Each interval adds another penalty
- **Cap:** Maximum penalties may apply (e.g., 3 per day)

### 5. **Grace Periods**
- **Standard:** 5-10 minutes forgiveness
- **Wrap period:** May be different for last meal
- **Application:** Subtracts from excess time
- **Purpose:** Prevents technical violations

### 6. **NDB (No Daily Bump) Rules**
- **SAG provision:** Makeup/wardrobe time adjusts meal timing
- **Calculation:** Reduces hours for meal penalty purposes
- **Cutoff:** Only applies if NDB time < cutoff interval
- **Purpose:** Accounts for non-working prep time

---

## Common Configurations

### Configuration 1: California Standard
```
Meal 1 Max: 5.0 hours
Meal 2 Max: 10.0 hours (cumulative)
Interval: 60 minutes
Penalty: 1 hour @ 1.0X
Grace: 0 minutes
```

---

### Configuration 2: SAG Theatrical
```
Meal 1 Max: 6.0 hours
Meal 2 Max: 6.0 hours (from meal 1 end)
Interval 1: 30 minutes
Interval 2: 60 minutes
Penalty Interval 1: 1 hour @ prevailing
Penalty Interval 2: 1 hour @ prevailing
Grace: 5 minutes
Wrap Grace: 10 minutes
```

---

### Configuration 3: SAG with Weekly Tiers
```
Daily:
- Meal 1 Max: 6.0 hours
- Penalty: 1 hour @ 1.0X per 30 min

Weekly Tier 1 (MPs 1-2):
- Penalty: 1 hour @ 1.5X per 30 min

Weekly Tier 2 (MPs 3-4):
- Penalty: 1 hour @ 2.0X per 30 min

Weekly Tier 3 (MPs 5+):
- Penalty: 2 hours @ 2.0X per 30 min
```

---

## Integration Points

### Upstream
1. **calculatePunchTime()** - Generates punch list with meals
2. **applyHtgRules()** - Main HTG orchestrator
3. **MP Rule configuration** - Database rules
4. **Timecard data** - Time in/out, meal times

### Downstream
1. **Gross calculation** - Penalty added to total gross
2. **Payroll** - Penalty appears on paycheck
3. **Reporting** - MP violations reported
4. **Compliance** - Track violations for labor law compliance

---

## Error Handling

### Validation Checks
- Maximum meals with penalty limit
- Meal detail list not empty
- Valid elapsed max hours
- Grace period within reasonable range

### Common Issues
1. **Missing meal detail:** Error if rule not configured
2. **Negative excess:** Shouldn't happen (protected by check)
3. **Division by zero:** Protected by interval checks
4. **Infinite loop:** Break conditions in while loop

---

## Testing Scenarios

### Test Case 1: On-Time Meal (No Penalty)
```
Input: 5 hours worked before meal 1
Max: 6 hours
Expected: $0 penalty
```

### Test Case 2: Late Meal (One Interval)
```
Input: 6.5 hours before meal
Max: 6.0 hours
Interval: 30 minutes
Expected: 1 penalty × 1 hour
```

### Test Case 3: Very Late Meal (Multiple Intervals)
```
Input: 7.5 hours before meal
Max: 6.0 hours
Interval: 30 minutes
Expected: 3 penalties × 1 hour
```

### Test Case 4: With Grace Period
```
Input: 6 hours 3 minutes before meal
Max: 6.0 hours
Grace: 5 minutes
Expected: $0 (within grace)
```

### Test Case 5: Weekly Tier Escalation
```
Input: 3rd MP of week, 1 hour late
Weekly MPs: 2 (becomes 3)
Expected: Use tier 2 rates (higher)
```

### Test Case 6: Second Meal Penalty
```
Input: Meal 1 on time, Meal 2 late
Expected: Penalty only for meal 2
```

---

## Regulatory Compliance

### California Labor Code Section 512
- **Requirement:** Meal period of 30+ minutes
- **Timing:** Before end of 5th hour
- **Second meal:** Before end of 10th hour
- **Penalty:** One hour of pay per violation
- **Waiver:** Must be mutual agreement

### Union Contract Requirements
- **SAG-AFTRA:** 6-hour maximum with grace
- **DGA:** Similar provisions
- **IATSE:** Varies by local
- **Teamsters:** Specific driver rules

### Audit Requirements
- Track all meal periods
- Document penalties paid
- Demonstrate compliance
- Reportable violations

---

## Summary

The Meal Penalty Rule system is essential for:

1. **Compliance** with California labor laws and union contracts
2. **Worker protection** by ensuring meal breaks
3. **Financial penalties** that discourage violations
4. **Progressive enforcement** through weekly tiers
5. **Grace periods** to prevent technical violations
6. **Accurate calculation** with interval-based progression

The system handles complex scenarios including NDB adjustments, weekly accumulation, and contract-specific grace periods, ensuring proper compensation when legally mandated meal breaks are delayed or missed.

---

**Version:** 1.0  
**Last Updated:** April 2, 2026  
**Document Owner:** Payroll Development Team

