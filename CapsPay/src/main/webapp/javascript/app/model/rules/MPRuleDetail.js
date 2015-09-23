Ext.define('CapsPay.model.rules.MPRuleDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'mpRuleDetailId',
	fields : [
			{
				name : 'mpRuleDetailId',
				type : 'int'
			},
			{
				name : 'mpRuleId',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			},
			{
				name : 'mealLengthMinimum',
				type : 'float'
			},
			{
				name : 'mealLengthMaximum',
				type : 'float'
			},
			{
				name : 'only1MealWithinCode',
				type : 'string'
			},
			{
				name : 'only1MealWithinAmount',
				type : 'float'
			},
			{
				name : 'maximumMealsWithPenalty',
				type : 'int'
			},
			{
				name : 'lastMealMinimumHoursCode',
				type : 'string'
			},
			{
				name : 'lastMealMinimumHoursAmount',
				type : 'float'
			},
			{
				name : 'lastMealTotalWorkMinimum',
				type : 'float'
			},
			{
				name : 'gracePeriod',
				type : 'int'
			},
			{
				name : 'gracePeriod2Diff',
				type : 'int'
			},
			{
				name : 'gracePeriod2',
				type : 'int'
			},
			{
				name : 'wrapGracePeriod',
				type : 'int'
			},
			{
				name : 'intervalMinutes',
				type : 'int'
			},
			{
				name : 'intervalMinutes2',
				type : 'int'
			},
			{
				name : 'meal2SameAsMeal1',
				type : 'int'
			},
			{
				name : 'allowFrenchHours',
				type : 'int'
			},
			{
				name : 'lastMealWalkingAllowed',
				type : 'int'
			},
			{
				name : 'lastMealWalkingGracePeriod',
				type : 'float'
			},
			{
				name : 'payLastMealTimeCode',
				type : 'string'
			},
			{
				name : 'mealsNd',
				type : 'int'
			},
			{
				name : 'mealNdInGoldTime',
				type : 'int'
			},
			{
				name : 'subtractMealInGoldTime',
				type : 'int'
			},
			{
				name : 'mpBuyoutAmount',
				type : 'float'
			},
			{
				name : 'penaltyTimeMinimum',
				type : 'float'
			},
			{
				name : 'penaltyTimeMaximum',
				type : 'float'
			},
			{
				name : 'penaltyIncrementMinutes',
				type : 'int'
			},
			{
				name : 'penaltyMeal1Rate',
				type : 'float'
			},
			{
				name : 'penaltyMeal1Code',
				type : 'string'
			},
			{
				name : 'ndbCutoffInterval',
				type : 'float'
			},
			{
				name : 'portalToPortal',
				type : 'int'
			},
			{
				name : 'includeTravelAM',
				type : 'int'
			},
			{
				name : 'includeTravelPM',
				type : 'int'
			},
			{
				name : 'includeMakeupAM',
				type : 'int'
			},
			{
				name : 'includeMakeupPM',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ],
	hasMany : 'CapsPay.model.rules.MPRuleMeal'
});