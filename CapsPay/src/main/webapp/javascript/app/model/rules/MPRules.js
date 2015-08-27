Ext.define('CapsPay.model.rules.MPRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* ot rules model for grid store */
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'mpRuleNum',
				type : 'int'
			},
			{
				name : 'mpName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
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
			},
			
			/* MP rules details model */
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
				name : 'mealLenMin',
				type : 'float'
			},
			{
				name : 'mealLenMax',
				type : 'float'
			},
			{
				name : 'only1MealWithinCode',
				type : 'string'
			},
			{
				name : 'only1MealWithinAmt',
				type : 'float'
			},
			{
				name : 'maxMealsWithPenalty',
				type : 'int'
			},
			{
				name : 'lastMealMinHrsCode',
				type : 'string'
			},
			{
				name : 'lastMealMinHrsAmt',
				type : 'float'
			},
			{
				name : 'lastMealTotalWorkMin',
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
				name : 'intervalMins',
				type : 'int'
			},
			{
				name : 'intervalMins2',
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
				name : 'mpBuyoutAmt',
				type : 'float'
			},
			{
				name : 'penaltyTimeMin',
				type : 'float'
			},
			{
				name : 'penaltyTimeMax',
				type : 'float'
			},
			{
				name : 'penaltyIncrementMins',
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
				name : 'inclTravelAM',
				type : 'int'
			},
			{
				name : 'inclTravelPM',
				type : 'int'
			},
			{
				name : 'inclMkupAM',
				type : 'int'
			},
			{
				name : 'inclMkupPM',
				type : 'int'
			},
			
			/* Meal penalty meal model */
			{
				name : 'mealNumber',
				type : 'int'
			},
			{
				name : 'mealIntervals',
				type : 'int'
			},
			{
				name : 'mealInterval1Code',
				type : 'string'
			},
			{
				name : 'mealInterval1Amt',
				type : 'float'
			},
			{
				name : 'mealInterval1PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval2Code',
				type : 'string'
			},
			{
				name : 'mealInterval2Amt',
				type : 'float'
			},
			{
				name : 'mealInterval2PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval3Code',
				type : 'string'
			},
			{
				name : 'mealInterval3Amt',
				type : 'float'
			},
			{
				name : 'mealInterval3PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval4Code',
				type : 'string'
			},
			{
				name : 'mealInterval4Amt',
				type : 'float'
			},
			{
				name : 'mealInterval4PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval5Code',
				type : 'string'
			},
			{
				name : 'mealInterval5Amt',
				type : 'float'
			},
			{
				name : 'mealInterval5PayHour',
				type : 'int'
			},
			{
				name : 'mealIntervalXMax',
				type : 'int'
			},
			{
				name : 'mealElapsedMin',
				type : 'float'
			},
			{
				name : 'mealElapsedMax',
				type : 'float'
			},
			{
				name : 'mealLateFlat',
				type : 'float'
			},
			{
				name : 'mealMissedFlat',
				type : 'float'
			}		
	
	]


});