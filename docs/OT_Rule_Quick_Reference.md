# Overtime (OT) Rule Calculation - Quick Reference Guide

## Method Signature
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

**Location:** `HtgServiceImpl.java` (Lines 3174-3650)

---

## Purpose in One Sentence
Applies overtime rules to time punches, calculating appropriate wage multipliers based on hours worked, gold time provisions, and Change of Day (COD) rules according to union contracts.

---

## Algorithm in 4 Steps

1. **Gold Time Check** - Calculate premium OT for extended shifts (backwards from end of day)
2. **OT Grid Application** - Apply multipliers based on accumulated hours
3. **COD Processing** - Handle midnight crossings with special rules
4. **Travel Time** - Allocate travel hours with min/max multiplier constraints

---

## Key Multipliers

| Multiplier | Common Name | Typical Usage |
|------------|-------------|---------------|
| **1.0x** | Straight time | Regular hours (0-8) |
| **1.5x** | Time and a half | Standard OT (8-12) |
| **2.0x** | Double time | Extended OT, Day 7, Holidays |
| **2.5x** | Gold time | Premium OT after 14-16 hours |

---

## Three Core Concepts

### 1. OT Grid (Stepped Multipliers)
```
Hours 0-8:    1.0x multiplier  ← First band
Hours 8-12:   1.5x multiplier  ← Second band
Hours 12+:    2.0x multiplier  ← Third band (and final)
```

**Rules:**
- Hours accumulate through bands sequentially
- Punches can span multiple bands (split calculation)
- Grid resets for COD changes (Day6/Day7)

---

### 2. Gold Time (Premium Overtime)
```
Elapsed Time: 16 hours
Gold Threshold: 14 hours
Gold Hours: 16 - 14 = 2 hours

Processing: Work BACKWARDS from end of day
Last 2 hours → Gold Time @ 2.5x (highest multiplier)
```

**Conditions:**
- ✅ Gold time supported for this contract
- ✅ Total elapsed hours > gold time threshold
- ✅ `isGoldOnElapsed == 1`

**Features:**
- Uses highest multiplier in OT grid
- Calculated from end of day backwards
- May round first hour up
- Only applies to work time (configurable)

---

### 3. Change of Day (COD) - Midnight Crossing
```
Work Schedule:
4:00 PM - 2:00 AM (crosses midnight)

Before Midnight (Day 6):  Regular OT grid
After Midnight (Day 7):   Day 7 OT grid or special rule
```

**COD Rule Options:**

| Rule | Effect | Example |
|------|--------|---------|
| **PayMin1.5** | Minimum 1.5x multiplier | min(current_mult, 1.5) |
| **NoPayButGuar** | No pay, counts to guarantee | mult = 0.0 |
| **DoubleMults** | Double current multiplier | mult × 2 |
| **Day6** | Use Day 6 OT grid | Different grid |
| **Day7** | Use Day 7 OT grid | Usually higher rates |
| **Holiday** | Use Holiday OT grid | Premium rates |

---

## Calculation Flow

```
INPUT: Time Punches
    │
    ▼
┌─────────────────────┐
│  Step 1: Gold Time  │
│  ✓ Check eligibility│
│  ✓ Calculate gold hrs│
│  ✓ Apply backwards  │
│  ✓ Use highest mult │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Step 2: OT Grid    │
│  ✓ Start at band 0  │
│  ✓ Accumulate hours │
│  ✓ Progress through │
│  ✓ Split if needed  │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Step 3: COD Check  │
│  ✓ Detect midnight  │
│  ✓ Apply COD rule   │
│  ✓ Adjust multiplier│
│  ✓ Or change grid   │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Step 4: Travel     │
│  ✓ Apply min/max    │
│  ✓ Allocate to grid │
└──────────┬──────────┘
           │
           ▼
OUTPUT: Punches with Multipliers
```

---

## Punch Allocation Scenarios

### Scenario 1: Punch Fits in Current Band
```java
if (hoursWorked + punchTime <= bandThreshold) {
    // Entire punch stays in current band
    punch.multiplier = currentBandMultiplier;
    hoursWorked += punchTime;
}
```

**Example:**
- Hours worked so far: 6
- Current band: 0-8 hrs @ 1.0x
- New punch: 1.5 hours
- Result: 1.5 hrs @ 1.0x (fits in band)

---

### Scenario 2: Punch Exceeds Band (Split)
```java
else if (hoursWorked < bandThreshold) {
    // Split punch across bands
    remainingInBand = bandThreshold - hoursWorked;
    
    // Part 1: Fits in current band
    punch1.hours = remainingInBand;
    punch1.multiplier = currentBandMultiplier;
    
    // Part 2: Continues to next band
    punch2.hours = punchTime - remainingInBand;
    nextBand();
    // Loop to process remaining hours
}
```

**Example:**
- Hours worked so far: 7
- Current band: 0-8 hrs @ 1.0x
- New punch: 3 hours
- Result:
  - 1 hr @ 1.0x (completes first band)
  - 2 hrs @ 1.5x (starts second band)

---

### Scenario 3: Already in Next Band
```java
else if (hoursWorked >= bandThreshold) {
    // Move to next band
    nextBand();
    // Retry allocation
}
```

---

## Quick Calculations

### Calculate Total Gross
```java
BigDecimal gross = BigDecimal.ZERO;
for (HtgDayPunchData punch : punchList) {
    if (punch.isActualWork == 1) {
        BigDecimal amount = punch.punchTime
            .multiply(punch.multiplier)
            .multiply(hourlyRate);
        gross = gross.add(amount);
    }
}
```

### Example
```
Base Rate: $25/hour
Punches:
  - 8 hrs @ 1.0x = 8 × 1.0 × $25 = $200
  - 2 hrs @ 1.5x = 2 × 1.5 × $25 = $75
  - 2 hrs @ 2.5x = 2 × 2.5 × $25 = $125
Total Gross = $400
```

---

## Common OT Grid Configurations

### Standard (8-Hour Day)
```
0-8 hrs:   1.0x
8-12 hrs:  1.5x
12+ hrs:   2.0x
```

### Long Form TV (10-Hour Day)
```
0-10 hrs:  1.0x
10-12 hrs: 1.5x
12+ hrs:   2.0x
```

### Day 6 (Sixth Consecutive Day)
```
0-8 hrs:   1.5x
8-12 hrs:  2.0x
12+ hrs:   2.5x
```

### Day 7 (Seventh Consecutive Day)
```
0-8 hrs:   2.0x
8+ hrs:    2.5x
```

### Holiday
```
All hours: 2.0x minimum
```

---

## Gold Time Quick Reference

### When Does Gold Time Apply?

✅ **YES** - Gold time applies when:
- Gold time is supported (contract provision)
- `isGoldOnElapsed == 1`
- Elapsed hours > gold time threshold
- Work time sufficient to trigger

❌ **NO** - Gold time doesn't apply when:
- Contract doesn't support it
- Short day (under threshold)
- Gold time disabled
- Only meal time exceeds threshold

### Gold Time Calculation
```
totalElapsed = timeOut - timeIn
goldThreshold = 14 hours (example)

if (totalElapsed > goldThreshold) {
    goldHours = totalElapsed - goldThreshold
    
    if (isGoldTimeRound1stHour) {
        goldHours = roundUp(goldHours)
    }
    
    // Apply from end backwards
    processGoldTime(goldHours)
}
```

---

## COD Rules Quick Reference

### PayMin[X] Rule
```java
// Example: PayMin1.5
BigDecimal codMultiplier = 1.5;
if (punch.multiplier < codMultiplier) {
    punch.multiplier = codMultiplier;
}
```

**Use Case:** Ensure minimum pay rate after midnight

---

### NoPayButGuar Rule
```java
punch.multiplier = 0.0;
// Hours still count toward guarantee
```

**Use Case:** Turn-around time (rest period) - no pay but counts as worked

---

### DoubleMults Rule
```java
punch.multiplier = punch.multiplier × 2;
```

**Use Case:** Penalty for insufficient rest between shifts

---

### Day6/Day7/Holiday Rule
```java
// Reset OT grid
currentBandIndex = 0;
hoursWorked = 0;
otGrid = codRule.getOtRuleMultiplierDetailList();

// Use new grid for remaining hours
```

**Use Case:** Premium day with different rate schedule

---

## Data Structure Quick Reference

### HtgDayPunchData
```java
punchType        // "WORK", "MEAL", "TRAVEL"
punchTime        // Hours (e.g., 1.5)
multiplier       // Pay multiplier (e.g., 1.5)
isActualWork     // 1 = work, 0 = meal
isOnGoldTime     // 1 = in gold time period
isCodGridChange  // 1 = crosses midnight
isCalculated     // 1 = already processed
```

### HtgOtRule
```java
ruleName                      // "SAG Feature Film"
isOtOnElapsed                 // 1 = elapsed time, 0 = work time
goldTimeAfterHours            // 14.0 (threshold)
isGoldTimeRound1stHour        // 1 = round up
travelMinMultiplier           // 1.0
travelMaxMultiplier           // 1.5
otRuleMultiplierDetailList    // List of OT grid bands
```

### OtRuleMultiplierDetailDto
```java
ruleHours       // 8.0, 12.0, 99.99
ruleMultiplier  // 1.0, 1.5, 2.0
sequence        // 1, 2, 3
```

---

## Debugging Checklist

### Issue: Wrong OT Multiplier

**Check:**
1. ☐ OT grid configuration for contract
2. ☐ Day code (Day1-7, Holiday)
3. ☐ Hours accumulated before this punch
4. ☐ COD rule if midnight crossing
5. ☐ Gold time if extended shift
6. ☐ Travel min/max if travel punch

**Debugging Steps:**
```java
// Log at key points
System.out.println("Hours worked: " + hoursWorked);
System.out.println("Current band: " + currentBandIndex);
System.out.println("Band threshold: " + otRuleMultiplier.getRuleHours());
System.out.println("Applied multiplier: " + punch.getMultiplier());
```

---

### Issue: Gold Time Not Calculating

**Check:**
1. ☐ `isGoldTimeSupported == 1`
2. ☐ `isGoldOnElapsed == 1`
3. ☐ Total elapsed hours
4. ☐ Gold time threshold setting
5. ☐ Work hours vs meal hours

**Debug:**
```java
System.out.println("Total hours: " + crewTimeCardHtgDetails.getTotalHours());
System.out.println("Gold threshold: " + otRule.getGoldTimeAfterHours());
System.out.println("Exceeds threshold: " + 
    (totalHours.compareTo(goldThreshold) > 0));
```

---

### Issue: COD Rule Not Working

**Check:**
1. ☐ `isCodGridChange == 1` on punch
2. ☐ `isCodChange == 1` on timecard
3. ☐ COD rule exists for this day
4. ☐ ProcessOption value
5. ☐ Hours before/after midnight

---

## Testing Quick Reference

### Test Data Template
```java
// Create OT grid
List<OtRuleMultiplierDetailDto> otGrid = Arrays.asList(
    new OtRuleMultiplierDetailDto(8.0, 1.0, 1),
    new OtRuleMultiplierDetailDto(12.0, 1.5, 2),
    new OtRuleMultiplierDetailDto(99.99, 2.0, 3)
);

// Create punch
HtgDayPunchData punch = new HtgDayPunchData();
punch.setPunchType("WORK");
punch.setPunchTime(new BigDecimal("10.0"));
punch.setStartTime(new BigDecimal("8.0"));
punch.setEndTime(new BigDecimal("18.0"));
punch.setIsActualWork(1);
punch.setIsCalculated(0);
```

### Assertions
```java
// Verify multipliers applied
assertEquals(2, outputPunchList.size());
assertEquals(new BigDecimal("1.0"), outputPunchList.get(0).getMultiplier());
assertEquals(new BigDecimal("1.5"), outputPunchList.get(1).getMultiplier());

// Verify hours split correctly
assertEquals(new BigDecimal("8.0"), outputPunchList.get(0).getPunchTime());
assertEquals(new BigDecimal("2.0"), outputPunchList.get(1).getPunchTime());
```

---

## Performance Tips

### Optimization Checklist
- ☐ Pre-validate OT grid (not empty, sequential)
- ☐ Cache rule lookups (don't re-query DB)
- ☐ Avoid unnecessary object creation
- ☐ Use BigDecimal efficiently (minimize scale operations)
- ☐ Short-circuit COD checks if no midnight crossing

### Complexity
- **Time:** O(n × m)
  - n = number of punches
  - m = number of OT bands
- **Space:** O(n)
  - n = output punch list size

---

## Common Mistakes to Avoid

### ❌ Don't Do This
```java
// DON'T reset hours for each punch
for (HtgDayPunchData punch : punchList) {
    hoursWorked = BigDecimal.ZERO;  // WRONG!
    // ...
}
```

### ✅ Do This Instead
```java
// DO accumulate hours across punches
hoursWorked = BigDecimal.ZERO;  // Once before loop
for (HtgDayPunchData punch : punchList) {
    hoursWorked = hoursWorked.add(punch.getPunchTime());
    // ...
}
```

---

### ❌ Don't Do This
```java
// DON'T apply gold time before regular OT
applyNormalOT();
applyGoldTime();  // WRONG order!
```

### ✅ Do This Instead
```java
// DO calculate gold time first
applyGoldTime();    // Process backwards first
applyNormalOT();    // Then process forwards
```

---

## State Codes and Union Contracts

### Common Contracts

| Contract | Gold Time | Day 6 | Day 7 | Notes |
|----------|-----------|-------|-------|-------|
| **SAG Feature** | 14 hrs | 1.5x start | 2.0x all | Screen Actors Guild |
| **DGA** | 14 hrs | 1.5x/2.0x | 2.0x all | Directors Guild |
| **IATSE Local 600** | 14 hrs | 1.5x/2.0x | 2.0x all | Cinematographers |
| **Teamsters 399** | 14 hrs | 1.5x/2.0x | 2.0x all | Drivers |
| **Long Form TV** | 10 hr day | Varies | 2.0x all | Episodic television |

---

## Formula Reference

### Basic Gross Calculation
```
Gross = Σ (Hours × Multiplier × Hourly Rate)
```

### Gold Time Calculation
```
Gold Hours = max(0, Elapsed Hours - Gold Threshold)

If Round First Hour:
    Gold Hours = ceiling(Gold Hours)
```

### Band Allocation
```
If (Accumulated + Punch Hours ≤ Band Threshold):
    Allocate all to current band
    
ElseIf (Accumulated < Band Threshold < Accumulated + Punch Hours):
    Split punch:
        Part 1 = Band Threshold - Accumulated → Current band
        Part 2 = Remainder → Next band(s)
        
Else:
    Move to next band
    Retry allocation
```

---

## Regulatory Compliance

### Key Requirements
- ✅ **FLSA**: Overtime after 40 hours/week (federal minimum)
- ✅ **State Laws**: California daily OT (8 hrs), double time (12 hrs)
- ✅ **Union Contracts**: Must follow collective bargaining agreements
- ✅ **Meal Periods**: Proper tracking and penalties
- ✅ **Rest Periods**: Turnaround time requirements
- ✅ **Audit Trail**: Complete calculation history

---

## Quick Formulas

### Convert Time to Decimal Hours
```
8:30 AM = 8.5 hours
2:45 PM = 14.75 hours (14 + 45/60)
```

### Calculate Elapsed Time
```
Time In:  8:00 AM (8.0)
Time Out: 6:30 PM (18.5)
Elapsed = 18.5 - 8.0 = 10.5 hours
```

### Calculate Work Time
```
Elapsed:  10.5 hours
Meal:     0.5 hours
Work = 10.5 - 0.5 = 10.0 hours
```

---

## Edge Cases

### Exactly on Band Boundary
```
Hours worked: 8.00 (exact)
Band threshold: 8.00
Result: Last hour at 1.0x (inclusive of boundary)
```

### Zero Hours Punch (Meal Only)
```
Punch: 0.5 hours, MEAL type
Result: Not allocated through OT grid
Multiplier: 0.0 (no pay)
```

### Multiple COD Crossings
```
Work from 4 PM to 4 AM (spans 2 midnights)
Result: Apply COD rule at each crossing
```

---

## Code Location Reference

```
File: HtgServiceImpl.java
Package: com.capspay.service.htg.impl

Line 3174-3238:  Gold time calculation
Line 3243-3523:  Normal OT grid + COD processing
Line 3524-3650:  Regular OT allocation
Line 3540-3592:  Travel time handling
```

---

## Related Methods

| Method | Purpose | Lines |
|--------|---------|-------|
| `applyHtgRules()` | Main HTG orchestrator | 54-1175 |
| `initRates()` | Initialize rates and rules | Location TBD |
| `processMealPeriods()` | Calculate meal periods | Location TBD |
| `calculateGross()` | Convert hours to wages | Location TBD |

---

## Troubleshooting Guide

| Symptom | Likely Cause | Solution |
|---------|--------------|----------|
| All hours at 1.0x | OT grid not applied | Check `isOtOnElapsed`, verify grid config |
| No gold time | Threshold not met | Verify elapsed hours, check threshold setting |
| Wrong COD rate | COD rule misconfigured | Check processOption, verify rule mapping |
| Travel wrong rate | Min/max not applied | Check travel multiplier settings |
| Punch missing | Filtered incorrectly | Check `isActualWork`, verify punch type |
| Negative hours | Calculation error | Check start/end times, verify logic |

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-04-02 | Initial quick reference created |

---

**Last Updated:** April 2, 2026  
**Document Owner:** Payroll Development Team  
**Review Frequency:** Quarterly (or when union contracts change)

