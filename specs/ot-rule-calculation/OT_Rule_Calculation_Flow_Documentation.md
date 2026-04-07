# Overtime (OT) Rule Calculation - Flow and Architecture Documentation

## Overview
The OT (Overtime) Rule Calculation is a core component of the HTG (Hours to Gross) service in the CapsPay payroll system. It handles the complex calculation of overtime multipliers based on hours worked, day codes, Change of Day (COD) rules, and gold time provisions according to union contracts and labor agreements.

## Location
**File:** `HtgServiceImpl.java`  
**Package:** `com.capspay.service.htg.impl`  
**Method:** `applyOtRule(CrewTimeCardHtgDetails, HtgTimecardDayDto, HtgOtRule, HtgMpRule, HtgCodRule, HtgCdRule, List<HtgDayPunchData>)`  
**Lines:** 3174-3650

## Purpose
This method applies overtime rules to timecard punch data, calculating appropriate wage multipliers based on:
- Hours worked in a day
- Day type (regular, Day 6, Day 7, holiday)
- Gold time provisions (premium overtime)
- Change of Day (COD) rules for work spanning multiple calendar days
- Travel time considerations
- Meal period handling

---

## Key Concepts

### 1. **Overtime Multipliers**
Multipliers determine the pay rate:
- **1.0x** = Straight time (regular pay)
- **1.5x** = Time and a half (common overtime)
- **2.0x** = Double time (Day 7, holidays, gold time)
- **Custom multipliers** based on contract rules

### 2. **Gold Time**
Premium overtime that kicks in after a certain number of elapsed hours (typically 14-16 hours). Gold time usually pays at the highest multiplier and is calculated differently from regular OT:
- Based on **elapsed time** (time from start to end including meals)
- Calculated from the **end of the day backwards**
- May be **rounded up** for the first hour

### 3. **Change of Day (COD)**
Work that crosses midnight may trigger special rules:
- **PayMin[X]**: Minimum multiplier of X
- **NoPayButGuar**: No pay but counts toward guarantees
- **DoubleMults**: Double the current multiplier
- **Day6/Day7/Holiday/Default**: Use specific day type's OT grid

### 4. **OT Rule Grid**
A stepped schedule of hours and multipliers:
```
Hours 0-8:   1.0x multiplier
Hours 8-12:  1.5x multiplier  
Hours 12+:   2.0x multiplier
```

### 5. **Elapsed vs Work Time**
- **Elapsed Time**: Total time from clock-in to clock-out (includes meals)
- **Work Time**: Actual work time (excludes meal periods)
- Rules can calculate OT on either basis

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
│    ├─► Apply Minimum Call                                 │
│    │                                                        │
│    └─► applyOtRule()  ◄── FOCUS                           │
│         │                                                   │
│         ├─► Calculate Gold Time                           │
│         ├─► Apply COD Rules                               │
│         ├─► Iterate OT Grid                               │
│         ├─► Apply Travel Multipliers                      │
│         └─► Return Modified Punch List                    │
│                                                             │
└────────────────────────────────────────────────────────────┘
```

### Data Flow Architecture
```
Input: 
  - HtgDayPunchData List (work/meal punches)
  - HtgOtRule (OT configuration)
  - COD Rules
    │
    ▼
┌─────────────────────────────┐
│  STEP 1: Gold Time Check    │
│  - Check if gold time applies │
│  - Calculate from end backwards│
│  - Apply highest multiplier  │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 2: Normal OT Grid     │
│  - Iterate punch list       │
│  - Apply OT grid multipliers│
│  - Track hours accumulated  │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 3: COD Processing     │
│  - Check for COD crossing   │
│  - Apply COD rules          │
│  - Adjust multipliers       │
└──────────┬──────────────────┘
           │
           ▼
┌─────────────────────────────┐
│  STEP 4: Travel Time        │
│  - Apply travel min/max     │
│  - Allocate across OT grid  │
└──────────┬──────────────────┘
           │
           ▼
Output: Modified punch list with multipliers
```

---

## Detailed Flow

### Entry Point
```java
private List<HtgDayPunchData> applyOtRule(
    CrewTimeCardHtgDetails crewTimeCardHtgDetails, 
    HtgTimecardDayDto tcd, 
    HtgOtRule otRule, 
    HtgMpRule mpRule, 
    HtgCodRule codRule, 
    HtgCdRule cdRule,  
    List<HtgDayPunchData> punchList
)
```

**Parameters:**
- `crewTimeCardHtgDetails`: Timecard details and accumulated totals
- `tcd`: Specific day's timecard data
- `otRule`: Overtime rules configuration
- `mpRule`: Meal period rules
- `codRule`: Change of Day rules
- `cdRule`: CD (Calendar Day?) rules
- `punchList`: List of time punches for the day

---

## Step-by-Step Process Flow

### Step 1: Gold Time Calculation (Lines 3182-3238)

#### 1.1 Check Gold Time Eligibility
```java
if (crewTimeCardHtgDetails.getIsGoldTimeSupported() == 1
    && otRule.getIsGoldOnElapsed() == 1
    && otRule.getGoldTimeAfterHours().compareTo(BigDecimal.ZERO) > 0
    && crewTimeCardHtgDetails.getTotalHours().compareTo(otRule.getGoldTimeAfterHours()) > 0)
```

**Conditions:**
- Gold time is supported for this employee/contract
- Gold time is calculated on elapsed time
- Gold time trigger hours are set (e.g., 14 hours)
- Total elapsed hours exceed gold time threshold

#### 1.2 Calculate Gold Hours
```java
BigDecimal goldHours = crewTimeCardHtgDetails.getTotalHours()
                       .subtract(otRule.getGoldTimeAfterHours());
```

**Optional Rounding:**
```java
if (otRule.getIsGoldTimeRound1stHour() == 1) {
    roundedGoldHours = roundedGoldHours.setScale(0, RoundingMode.UP);
}
```

#### 1.3 Apply Gold Time Multiplier
```java
// Get highest multiplier from OT grid
otRuleMultiplier = otRuleDetailMultipliers.get(otRuleDetailMultipliers.size() - 1);
```

#### 1.4 Process Gold Time Backwards
**Algorithm:**
- Start from last punch in the day
- Work backwards through punch list
- Allocate gold hours to punches
- Mark punches as "on gold time"
- Stop when gold hours exhausted

```java
for (int j = punchList.size() - 1; j >= 0 && goldHours.compareTo(BigDecimal.ZERO) > 0; j--) {
    HtgDayPunchData htgDayPunchData = punchList.get(j);
    
    // Create gold time punch
    HtgDayPunchData punchData = new HtgDayPunchData();
    punchData.setIsOnGoldTime(1);
    punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
    
    // Handle actual work vs meal
    if (htgDayPunchData.getIsActualWork() == 1 
        || mpRule.getIsSubtractMealInGoldTime() == 1) {
        // Allocate gold hours to this punch
    }
}
```

---

### Step 2: Normal OT Grid Application (Lines 3243-3650)

#### 2.1 Initialize OT Grid
```java
int i = 0;  // OT grid index
otRuleMultiplier = otRuleDetailMultipliers.get(i);  // Start with first band
hoursWorked = BigDecimal.ZERO;  // Reset hours counter
```

#### 2.2 Iterate Through Punches
```java
for (int j = 0; j < punchList.size(); j++) {
    HtgDayPunchData htgDayPunchData = punchList.get(j);
    
    // Skip if already processed (gold time)
    while (htgDayPunchData.getIsCalculated() == 0) {
        // Process this punch
    }
}
```

#### 2.3 Three Allocation Scenarios

**Scenario A: Punch Fits in Current OT Band**
```java
if (hoursWorked.add(htgDayPunchData.getPunchTime())
    .compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
    
    // Full punch fits in current band
    hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
    punchData.setPunchTime(htgDayPunchData.getPunchTime());
    punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
    
    htgDayPunchData.setIsCalculated(1);
    break;  // Done with this punch
}
```

**Scenario B: Punch Partially Exceeds Band**
```java
else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
    // Partial hours fit in current band
    BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
    
    punchData.setPunchTime(temp);
    punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
    
    // Update punch for remaining hours
    htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
    htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
    
    hoursWorked = hoursWorked.add(temp);
    
    // Move to next OT band
    otRuleMultiplier = otRuleDetailMultipliers.get(++i);
    // Loop continues for remaining hours
}
```

**Scenario C: Already Exceeded Band**
```java
else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
    // Already in next band, advance
    otRuleMultiplier = otRuleDetailMultipliers.get(++i);
    correctPunchList.remove(punchData);  // Remove incorrectly created punch
}
```

---

### Step 3: Change of Day (COD) Processing (Lines 3282-3522)

#### 3.1 Detect COD Crossing
```java
if (htgDayPunchData.getIsCodGridChange() == 1 
    && crewTimeCardHtgDetails.getIsCodChange() == 1) {
    // Work crosses midnight
}
```

#### 3.2 COD Rule Options

**Option 1: PayMin[X] - Minimum Multiplier**
```java
if (codRule.getProcessOption().startsWith("PayMin")) {
    // Extract multiplier from "PayMin1.5" -> 1.5
    BigDecimal mult = new BigDecimal(codRule.getProcessOption().substring(6))
                      .multiply(MULTIPLIER_100X);
    
    // Apply if greater than current multiplier
    if (mult.compareTo(punchData.getMultiplier()) > 0) {
        punchData.setMultiplier(mult);
    }
}
```

**Option 2: NoPayButGuar - No Pay**
```java
if ("NoPayButGuar".equalsIgnoreCase(codRule.getProcessOption())) {
    punchData.setMultiplier(BigDecimal.ZERO);
    // Hours still count toward guarantees
}
```

**Option 3: DoubleMults - Double Current**
```java
if ("DoubleMults".equalsIgnoreCase(codRule.getProcessOption())) {
    BigDecimal mult = punchData.getMultiplier().multiply(new BigDecimal(2));
    punchData.setMultiplier(mult);
}
```

**Option 4: Day6/Day7/Holiday/Default - Use Special Grid**
```java
if ("Day6".equalsIgnoreCase(codRule.getProcessOption()) 
    || "Day7".equalsIgnoreCase(codRule.getProcessOption())
    || "Holiday".equalsIgnoreCase(codRule.getProcessOption())) {
    
    // Reset OT grid to use COD-specific multipliers
    if (!isCodBandAssigned) {
        isCodBandAssigned = true;
        i = 0;
        hoursWorked = BigDecimal.ZERO;
    }
    
    // Load COD rule's OT grid
    otRuleDetailMultipliers = codRule.getOtRuleMultiplierDetailList();
    otRuleMultiplier = otRuleDetailMultipliers.get(i);
    
    // Apply new grid to remaining hours
}
```

#### 3.3 Next Day COD Rule
```java
HtgCodRule codNextDayRule = crewTimeCardHtgDetails.getCodNextDayRules()
                            .get(tcd.getGridDate());

if (codNextDayRule != null && StringUtils.isNotBlank(codNextDayRule.getProcessOption())) {
    // Apply next day's COD rules
    // Similar logic as current day COD
}
```

---

### Step 4: Travel Time Handling (Lines 3540-3592)

#### 4.1 Check for Travel Time
```java
if (tcd.getTravelHours().compareTo(BigDecimal.ZERO) > 0 
    && tcd.getTimeOut().compareTo(htgDayPunchData.getEndTime()) == 0) {
    // Travel time exists and this is the last punch
}
```

#### 4.2 Apply Travel Multiplier Limits
```java
if (punchData.getIsTravel() == 1) {
    // Min multiplier
    if (otRule.getTravelMinMultiplier().compareTo(BigDecimal.ZERO) > 0 
        && punchData.getMultiplier().compareTo(otRule.getTravelMinMultiplier()) < 0) {
        punchData.setMultiplier(otRule.getTravelMinMultiplier());
    }
    
    // Max multiplier
    if (otRule.getTravelMaxMultiplier().compareTo(BigDecimal.ZERO) > 0 
        && punchData.getMultiplier().compareTo(otRule.getTravelMaxMultiplier()) > 0) {
        punchData.setMultiplier(otRule.getTravelMaxMultiplier());
    }
}
```

#### 4.3 Allocate Travel Hours Across OT Grid
```java
// If travel fits in current band
if (hoursWorked.add(tcd.getTravelHours()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
    // Create single travel punch
    DTpunchData = new HtgDayPunchData();
    DTpunchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
    DTpunchData.setPunchType(TC_STATUS_TRAVEL);
    DTpunchData.setPunchTime(tcd.getTravelHours());
    correctPunchList.add(DTpunchData);
} else {
    // Split travel across multiple OT bands
    for (int k = 0; k < otRuleDetailMultipliers.size() - 1; k++) {
        // Calculate travel punch time for this band
        BigDecimal tvPunchTime = /* complex calculation */;
        
        // Create travel punch for this band
        DTpunchData = new HtgDayPunchData();
        DTpunchData.setMultiplier(otRuleDetailMultipliers.get(k).getRuleMultiplier());
        DTpunchData.setPunchTime(tvPunchTime);
        correctPunchList.add(DTpunchData);
    }
}
```

---

## Key Data Structures

### HtgOtRule
```java
public class HtgOtRule {
    // Rule identification
    private int otRuleId;
    private String ruleName;
    
    // Calculation method
    private String ruleCalcMethod;
    private int isOtOnElapsed;           // Calculate OT on elapsed vs work time
    
    // Weekly OT
    private BigDecimal weekOtAfter;      // Weekly OT threshold
    private String weekTotalCalcMethod;
    private String workTotalDaysToCount;
    
    // Gold time
    private int isGoldOnElapsed;
    private BigDecimal goldTimeAfterHours;  // Gold time kicks in after X hours
    private int isGoldTimeRound1stHour;     // Round first hour of gold time up
    
    // Travel
    private BigDecimal travelMinMultiplier;
    private BigDecimal travelMaxMultiplier;
    private int isIncludeTravelInWorkTotal;
    
    // OT Grid
    private List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;
    
    // State tracking
    private int currentIndicator;  // Current position in OT grid
}
```

### OtRuleMultiplierDetailDto
```java
public class OtRuleMultiplierDetailDto {
    private BigDecimal ruleHours;        // Hours threshold for this band
    private BigDecimal ruleMultiplier;   // Multiplier for this band
    private int sequence;                // Order in the grid
}
```

**Example OT Grid:**
```java
[
    { ruleHours: 8.00,  ruleMultiplier: 1.0 },   // Hours 0-8:   Straight time
    { ruleHours: 12.00, ruleMultiplier: 1.5 },   // Hours 8-12:  Time and a half
    { ruleHours: 99.99, ruleMultiplier: 2.0 }    // Hours 12+:   Double time
]
```

### HtgDayPunchData
```java
public class HtgDayPunchData {
    // Punch details
    private String punchType;         // WORK, MEAL, TRAVEL
    private BigDecimal startTime;     // Start time in hours (e.g., 8.5 = 8:30 AM)
    private BigDecimal endTime;       // End time in hours
    private BigDecimal punchTime;     // Duration in hours
    
    // Classification
    private int isActualWork;         // 1 = actual work, 0 = meal/break
    private int isGuaranteedWork;
    private int isMealCancelled;
    private int isTravel;
    
    // OT calculation
    private BigDecimal multiplier;    // Pay multiplier (1.0, 1.5, 2.0, etc.)
    private int isOnGoldTime;         // 1 = in gold time period
    private int isWorkOnGoldTime;     // 1 = actual work during gold time
    private int isCalculated;         // 1 = already processed
    
    // COD
    private int isCodGridChange;      // 1 = crosses midnight
}
```

### HtgCodRule
```java
public class HtgCodRule {
    private int changeOfDayRuleId;
    private String ruleName;
    private String processOption;     // PayMin1.5, NoPayButGuar, DoubleMults, Day6, Day7, etc.
    
    // If processOption is Day6/Day7/Holiday/Default
    private List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;
}
```

---

## Business Rules

### 1. **Gold Time Priority**
- Gold time is calculated FIRST, working backwards from end of day
- Uses the highest multiplier in the OT grid
- Only applies to work time (unless meal subtract rule applies)
- May be rounded up for first hour

### 2. **OT Grid Progression**
- Hours accumulate through the grid from first to last band
- Once a band's threshold is exceeded, next band applies
- Punches can span multiple bands (split calculation)
- Grid resets for COD changes (Day6/Day7/Holiday)

### 3. **Elapsed vs Work Time**
- **Elapsed time**: Includes meal periods
- **Work time**: Excludes meal periods
- `isOtOnElapsed` flag determines which basis to use
- Gold time typically uses elapsed time

### 4. **Travel Time**
- Subject to min/max multiplier constraints
- Allocated through OT grid like work time
- May or may not count toward weekly totals
- Processed after regular work punches

### 5. **COD Rules**
- Apply when work crosses midnight
- Can change multipliers or OT grid entirely
- Next day rule applies to hours after midnight
- Current day rule applies to hours before midnight

### 6. **Meal Periods**
- Not allocated through OT grid (multiplier = 0)
- May or may not count in elapsed time
- Cancelled meals may be paid
- Gold time handling configurable

---

## Calculation Examples

### Example 1: Simple OT Day (No Gold Time, No COD)

**Setup:**
- OT Grid: 0-8 hrs @ 1.0x, 8-12 hrs @ 1.5x, 12+ hrs @ 2.0x
- Work: 10 hours straight

**Punch List Input:**
```
[ { type: WORK, hours: 10, startTime: 8.0, endTime: 18.0 } ]
```

**Processing:**
1. Check gold time: Not applicable (< threshold)
2. Apply OT grid:
   - First 8 hours @ 1.0x = Punch { hours: 8.0, multiplier: 1.0 }
   - Next 2 hours @ 1.5x = Punch { hours: 2.0, multiplier: 1.5 }

**Punch List Output:**
```
[
    { type: WORK, hours: 8.0, multiplier: 1.0, startTime: 8.0, endTime: 16.0 },
    { type: WORK, hours: 2.0, multiplier: 1.5, startTime: 16.0, endTime: 18.0 }
]
```

**Gross Calculation:**
- Base rate: $20/hour
- Gross = (8.0 × 1.0 × $20) + (2.0 × 1.5 × $20)
- Gross = $160 + $60 = $220

---

### Example 2: Gold Time Day

**Setup:**
- OT Grid: 0-8 hrs @ 1.0x, 8-12 hrs @ 1.5x, 12-16 hrs @ 2.0x, 16+ hrs @ 2.5x
- Gold time after 14 elapsed hours @ 2.5x (highest multiplier)
- Work: 16 hours with 1 hour meal (15 work hours)

**Punch List Input:**
```
[
    { type: WORK, hours: 6.0, startTime: 8.0, endTime: 14.0 },
    { type: MEAL, hours: 1.0, startTime: 14.0, endTime: 15.0 },
    { type: WORK, hours: 9.0, startTime: 15.0, endTime: 24.0 }
]
```

**Processing:**

**Step 1: Gold Time Calculation**
- Total elapsed: 16 hours
- Gold time threshold: 14 hours
- Gold hours: 16 - 14 = 2 hours
- Work backwards from end:
  - Last punch (9 hrs work): First 2 hrs are gold time @ 2.5x
  - Remaining 7 hrs will go through normal OT grid

**Step 2: Normal OT Grid** (after removing gold time):
- Remaining work: 6 hrs + 7 hrs = 13 hrs
- First 8 hrs @ 1.0x
- Next 4 hrs @ 1.5x
- Next 1 hr @ 2.0x

**Punch List Output:**
```
[
    { type: WORK, hours: 6.0, multiplier: 1.0 },
    { type: MEAL, hours: 1.0, multiplier: 0.0 },
    { type: WORK, hours: 2.0, multiplier: 1.0 },
    { type: WORK, hours: 4.0, multiplier: 1.5 },
    { type: WORK, hours: 1.0, multiplier: 2.0 },
    { type: WORK, hours: 2.0, multiplier: 2.5, isOnGoldTime: 1 }
]
```

**Gross Calculation (@ $20/hour):**
- 8 hrs @ 1.0x = $160
- 4 hrs @ 1.5x = $120
- 1 hr @ 2.0x = $40
- 2 hrs @ 2.5x = $100
- **Total = $420**

---

### Example 3: COD with PayMin Rule

**Setup:**
- OT Grid: 0-8 hrs @ 1.0x, 8-12 hrs @ 1.5x, 12+ hrs @ 2.0x
- COD Rule: PayMin1.5 (minimum 1.5x after midnight)
- Work: 10 hours, crosses midnight at hour 8

**Punch List Input:**
```
[
    { type: WORK, hours: 8.0, startTime: 16.0, endTime: 24.0 },  // Before midnight
    { type: WORK, hours: 2.0, startTime: 24.0, endTime: 26.0, isCodGridChange: 1 }  // After midnight
]
```

**Processing:**

**Before Midnight:**
- 8 hours @ 1.0x (fits in first band)

**After Midnight (COD):**
- Normal grid would give 1.5x (hours 8-10)
- COD PayMin1.5 rule applies
- Multiplier = max(1.5x, 1.5x) = 1.5x
- Result: 2 hours @ 1.5x

**Punch List Output:**
```
[
    { type: WORK, hours: 8.0, multiplier: 1.0 },
    { type: WORK, hours: 2.0, multiplier: 1.5 }
]
```

---

### Example 4: COD with Day7 Rule

**Setup:**
- Regular OT Grid: 0-8 hrs @ 1.0x, 8-12 hrs @ 1.5x, 12+ hrs @ 2.0x
- Day7 COD Rule with Day7 Grid: 0-8 hrs @ 1.5x, 8-12 hrs @ 2.0x, 12+ hrs @ 2.5x
- Work: 10 hours, crosses midnight at hour 6 into Day 7

**Punch List Input:**
```
[
    { type: WORK, hours: 6.0, startTime: 18.0, endTime: 24.0 },  // Before midnight (Day 6)
    { type: WORK, hours: 4.0, startTime: 24.0, endTime: 28.0, isCodGridChange: 1 }  // After midnight (Day 7)
]
```

**Processing:**

**Before Midnight (Day 6):**
- 6 hours @ 1.0x (regular grid)

**After Midnight (Day 7):**
- COD rule triggers Day7 grid
- Reset: hours = 0, grid = Day7
- 4 hours @ 1.5x (first band of Day7 grid)

**Punch List Output:**
```
[
    { type: WORK, hours: 6.0, multiplier: 1.0 },
    { type: WORK, hours: 4.0, multiplier: 1.5 }  // Day 7 rate
]
```

---

## Integration Points

### Upstream Dependencies
1. **applyHtgRules()** - Main HTG orchestrator
2. **Timecard data** - Time in/out, meal periods
3. **Rule configuration** - OT rules, MP rules, COD rules
4. **Employee setup** - Gold time eligibility, union contract

### Downstream Dependencies
1. **Gross calculation** - Uses multipliers to calculate pay
2. **Payroll processing** - Final wages
3. **Reporting** - Hour breakdowns by multiplier
4. **Tax calculation** - Different taxes for different wage types

---

## Error Handling

### Current Implementation
- Minimal explicit error handling
- Relies on upstream try-catch blocks
- Assumes valid data from rule configuration

### Potential Issues
1. **Empty OT grid** - Would cause IndexOutOfBoundsException
2. **Null punch list** - Would cause NullPointerException
3. **Invalid COD rules** - May apply incorrect multipliers
4. **Infinite loops** - If OT grid not properly incremented

---

## Performance Considerations

### Efficiency
- **Time Complexity:** O(n × m)
  - n = number of punches in day
  - m = number of OT grid bands
- **Gold time processing:** O(n) backwards iteration
- **COD processing:** Nested iterations possible

### Optimization Opportunities
1. **Pre-validate OT grid** - Ensure proper configuration
2. **Cache rule lookups** - Avoid repeated database hits
3. **Simplify COD logic** - Reduce nested conditionals
4. **Batch punch creation** - Reduce object creation overhead

---

## Testing Scenarios

### Test Case 1: Basic OT (8-10 hours)
- Input: 10 work hours
- Expected: 8 hrs @ 1.0x + 2 hrs @ 1.5x

### Test Case 2: Gold Time
- Input: 16 elapsed hours, 15 work hours
- Expected: Last 2 hours @ gold multiplier

### Test Case 3: COD PayMin
- Input: Work crosses midnight with PayMin rule
- Expected: Post-midnight hours at minimum multiplier

### Test Case 4: COD Day7
- Input: Work crosses into Day 7
- Expected: Post-midnight hours use Day 7 grid

### Test Case 5: Travel Time
- Input: 10 work hours + 2 travel hours
- Expected: Travel allocated through OT grid with limits

### Test Case 6: Meal Periods
- Input: 8 work + 1 meal + 4 work hours
- Expected: Meal not in OT grid, work hours accumulated

### Test Case 7: Edge Case - Exactly on Band Boundary
- Input: Exactly 8.00 hours
- Expected: All hours at first multiplier, no OT

### Test Case 8: Multiple COD Crossings
- Input: Work spans 3 calendar days
- Expected: COD rules applied at each crossing

---

## Common Issues and Troubleshooting

### Issue 1: Incorrect OT Multiplier
**Symptoms:** Employee getting wrong pay rate  
**Check:**
- OT grid configuration for this contract
- Day code (Day1-7, Holiday)
- COD rule applicability
- Gold time threshold and current hours

### Issue 2: Gold Time Not Calculating
**Symptoms:** No gold time despite long day  
**Check:**
- `isGoldTimeSupported` flag
- `isGoldOnElapsed` setting
- `goldTimeAfterHours` threshold
- Total elapsed hours vs work hours

### Issue 3: Travel Time Wrong Multiplier
**Symptoms:** Travel not respecting min/max  
**Check:**
- `travelMinMultiplier` setting
- `travelMaxMultiplier` setting
- OT grid position when travel added
- Travel time calculation logic

### Issue 4: COD Rule Not Applying
**Symptoms:** Midnight crossing not changing rate  
**Check:**
- `isCodGridChange` flag on punch
- `isCodChange` on timecard details
- COD rule configuration
- processOption value

---

## Regulatory Compliance

### Union Contracts
- Must accurately implement union agreement provisions
- Gold time rules vary by contract
- Day 6/Day 7 premiums required
- Meal period rules must be followed

### Labor Laws
- **FLSA (Fair Labor Standards Act):** Overtime requirements
- **State laws:** California, New York have stricter rules
- **Rest periods:** Must be tracked and paid correctly
- **Spread of hours:** Some jurisdictions require premium for long shifts

### Audit Requirements
- Complete audit trail of OT calculations
- Ability to recreate calculations
- Rule versioning and effective dates
- Exception reporting

---

## Future Enhancements

### Potential Improvements
1. **Rule validation** - Pre-check OT grid integrity
2. **Enhanced logging** - Trace each calculation decision
3. **Performance optimization** - Cache and batch processing
4. **Unit test coverage** - Comprehensive test suite
5. **Documentation** - Inline comments explaining business rules
6. **Refactoring** - Extract COD logic to separate methods
7. **Error handling** - Graceful handling of edge cases

### Refactoring Opportunities
1. Extract gold time logic to separate method
2. Create COD processor class
3. Implement strategy pattern for different OT calculation methods
4. Add builder pattern for punch creation
5. Create OT grid validator

---

## Glossary

| Term | Definition |
|------|------------|
| **OT** | Overtime - Premium pay for hours worked beyond standard |
| **HTG** | Hours to Gross - Process of converting hours to wages |
| **Gold Time** | Premium overtime after extended shift (typically 14-16 hours) |
| **COD** | Change of Day - Work that crosses midnight |
| **Multiplier** | Pay rate factor (1.0 = straight time, 1.5 = time and a half, etc.) |
| **Elapsed Time** | Total time from start to end including meals |
| **Work Time** | Actual work time excluding meals |
| **OT Grid** | Stepped schedule of hours and corresponding multipliers |
| **Day 6** | Sixth consecutive work day (typically higher rates) |
| **Day 7** | Seventh consecutive work day (typically double time) |
| **Punch** | Time entry (clock in/out, meal start/end) |

---

## Contact and Support

### Code Ownership
- **Service**: HtgService
- **Implementation**: HtgServiceImpl
- **Package**: com.capspay.service.htg.impl

### Related Documentation
- HTG calculation overview
- Meal period rules
- Weekly OT calculation
- Union contract specifications

---

## Version History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-04-02 | System | Initial documentation created |

---

## Summary

The `applyOtRule` method is a critical component of the payroll calculation system that ensures accurate overtime pay according to union contracts and labor laws. It:

1. **Calculates** gold time for extended shifts
2. **Applies** appropriate wage multipliers based on hours worked
3. **Handles** complex Change of Day scenarios
4. **Processes** travel time with constraints
5. **Ensures** compliance with union contracts and labor laws

The method demonstrates sophisticated business logic to handle complex entertainment industry payroll requirements while maintaining accuracy and audit capability.

