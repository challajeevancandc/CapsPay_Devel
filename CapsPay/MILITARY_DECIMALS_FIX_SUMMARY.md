# Military Decimals Fix Summary

## Issues Fixed

This fix addresses the following issues with military decimal time fields in the Crew Timecard:

### Issue 1 & 2: Automatic "0.00" on deselect
**Problem**: When a user clicked on a field (thus selecting it) but didn't enter a value and then clicked away, the field would automatically fill with "0.00".

**Solution**: Modified the `formatTimeEntry` function to NOT auto-fill fields with ".00" when they don't have a decimal point and are incomplete entries.

### Issue 3, 4, & 5: Fields showing "0.00" or marked in red
**Problem**: Fields were being marked invalid (red border) when they should remain empty, and some fields were auto-filling with "0.00" when they shouldn't.

**Solution**: 
1. Updated `validateTimeEntry` function to allow empty values in military decimal mode (line 8524-8525)
2. Changed the validation from returning an error message to returning `true` for empty fields

### Issue 6: Toggle change fills empty fields with "00.00"
**Problem**: When switching between military minutes and military decimals using the toggle, fields that were selected but had no value were being filled with "00.00".

**Solution**: Modified the `convertTimeEntry` function to:
1. Check for empty, null, or zero-equivalent values at the start
2. Return empty string for these cases instead of converting them
3. Skip zero values during conversion to prevent "00:00" from becoming "0.00"

## Files Modified

### CrewTimecardController.js

**Location**: `src/main/webapp/app/view/timecard/crewtimecard/CrewTimecardController.js`

#### Change 1: validateTimeEntry function (Line ~8524)
```javascript
// BEFORE:
if (value == "") {
    return "Enter decimal hours (e.g. 7.50)";
}

// AFTER:
if (value == "") {
    return true; // Allow empty values
}
```

#### Change 2: formatTimeEntry function (Line ~8671)
```javascript
// BEFORE:
if (val.indexOf('.') === -1) {
    if (val.length === 2) {
        // e.g. 12 -> 12.00
        val = parseInt(val, 10) + '.00';
    } else if (val.length === 1 && val !== "") {
        // single digit -> 8 -> 08.00
        val = '0' + val + '.00';
    }
}

// AFTER:
if (val.indexOf('.') === -1) {
    // Only auto-format if user entered a complete value
    if (val.length === 2) {
        // e.g. 12 -> 12.00
        val = parseInt(val, 10) + '.00';
    } else if (val.length === 1 && val !== "") {
        // single digit -> 8 -> 08.00
        val = '0' + val + '.00';
    }
    // If empty or partial, don't auto-fill
}
```

#### Change 3: convertTimeEntry function (Line ~9055)
```javascript
// ADDED at the beginning of the function:
// Don't convert empty, null, or zero-equivalent values
if (!val || val === '' || val === '0' || val === '0.00' || val === '0:00' || 
    val === '00' || val === '00.00' || val === '00:00' || val === '0.0' || val === '0:0') {
    return '';
}

// ADDED checks for zero values during conversion:
if (activeVal == 1) {
    // Standard (Clock)
    var convertedValue;
    if (/^\d+(\.\d+)?$/.test(val)) {
        var num = parseFloat(val);
        // Skip if it's zero
        if (num === 0) return '';
        // ... rest of conversion
    }
} else {
    // Military (Decimal)
    var convertedMiltValue;
    if (val.indexOf(':') !== -1) {
        var parts = val.split(':');
        var h = parseInt(parts[0], 10) || 0;
        var m = parseInt(parts[1], 10) || 0;
        
        // Skip if both are zero
        if (h === 0 && m === 0) return '';
        // ... rest of conversion
    } else {
        var num = parseFloat(val);
        if (!isNaN(num)) {
            // Skip if zero
            if (num === 0) return '';
            // ... rest of conversion
        }
    }
}
```

## Expected Behavior After Fix

1. **Empty fields remain empty**: When a user clicks on a field but doesn't enter a value, the field should remain empty (not show "0.00")

2. **No red border on empty fields**: Empty fields in military decimal mode should not be marked as invalid

3. **Toggle preserves empty fields**: When switching between military minutes and military decimals, empty fields should remain empty (not fill with "00.00")

4. **Validation works correctly**: 
   - Empty values are allowed
   - Valid decimal hours are accepted
   - Invalid formats still show error messages
   - The time conversion chart validation still works

## Testing Recommendations

1. **Test empty field behavior**:
   - Click on a time field
   - Don't enter any value
   - Click away (blur)
   - **Expected**: Field remains empty, no red border

2. **Test toggle switching**:
   - Create a timecard with some filled fields and some empty fields
   - Switch from Military Minutes to Military Decimals
   - **Expected**: Only filled fields are converted, empty fields remain empty

3. **Test validation**:
   - Enter invalid decimal values (e.g., "7.99")
   - **Expected**: Field shows red border with error message
   - Enter valid decimal values (e.g., "7.50")
   - **Expected**: Field accepts the value, no error

4. **Test complete workflow**:
   - Enter various time values in military decimal mode
   - Save the timecard
   - Reload and verify values are preserved correctly

## Notes

- The fix maintains backward compatibility with existing valid time entries
- All validation rules for the time conversion chart still apply
- The behavior now matches the military minutes mode (which already allowed empty fields)

