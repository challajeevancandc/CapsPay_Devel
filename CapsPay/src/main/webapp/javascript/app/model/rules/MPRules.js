Ext.define('CapsPay.model.rules.MPRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* ot rules model for grid store */
			{
				name : 'id'
			},
			{
				name : 'mpRuleNum'
			},
			{
				name : 'mpName'
			},
			{
				name : 'description'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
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
				name : 'effectiveDate'
			},
			{
				name : 'mealLenMin'
			},
			{
				name : 'mealLenMax'
			},
			{
				name : 'only1MealWithinCode'
			},
			{
				name : 'only1MealWithinAmt'
			},
			{
				name : 'maxMealsWithPenalty'
			},
			{
				name : 'lastMealMinHrsCode'
			},
			{
				name : 'lastMealMinHrsAmt'
			},
			{
				name : 'lastMealTotalWorkMin'
			},
			{
				name : 'gracePeriod'
			},
			{
				name : 'gracePeriod2Diff'
			},
			{
				name : 'gracePeriod2'
			},
			{
				name : 'wrapGracePeriod'
			},
			{
				name : 'intervalMins'
			},
			{
				name : 'intervalMins2'
			},
			{
				name : 'meal2SameAsMeal1'
			},
			{
				name : 'allowFrenchHours'
			},
			{
				name : 'lastMealWalkingAllowed'
			},
			{
				name : 'lastMealWalkingGracePeriod'
			},
			{
				name : 'payLastMealTimeCode'
			},
			{
				name : 'mealsNd'
			},
			{
				name : 'mealNdInGoldTime'
			},
			{
				name : 'subtractMealInGoldTime'
			},
			{
				name : 'mpBuyoutAmt'
			},
			{
				name : 'penaltyTimeMin'
			},
			{
				name : 'penaltyTimeMax'
			},
			{
				name : 'penaltyIncrementMins'
			},
			{
				name : 'penaltyMeal1Rate'
			},
			{
				name : 'penaltyMeal1Code'
			},
			{
				name : 'ndbCutoffInterval'
			},
			{
				name : 'portalToPortal'
			},
			{
				name : 'inclTravelAM'
			},
			{
				name : 'inclTravelPM'
			},
			{
				name : 'inclMkupAM'
			},
			{
				name : 'inclMkupPM'
			},
			
			/* Meal penalty meal model */
			{
				name : 'mealNumber'
			},
			{
				name : 'mealIntervals'
			},
			{
				name : 'mealInterval1Code'
			},
			{
				name : 'mealInterval1Amt'
			},
			{
				name : 'mealInterval1PayHour'
			},
			{
				name : 'mealInterval2Code'
			},
			{
				name : 'mealInterval2Amt'
			},
			{
				name : 'mealInterval2PayHour'
			},
			{
				name : 'mealInterval3Code'
			},
			{
				name : 'mealInterval3Amt'
			},
			{
				name : 'mealInterval3PayHour'
			},
			{
				name : 'mealInterval4Code'
			},
			{
				name : 'mealInterval4Amt'
			},
			{
				name : 'mealInterval4PayHour'
			},
			{
				name : 'mealInterval5Code'
			},
			{
				name : 'mealInterval5Amt'
			},
			{
				name : 'mealInterval5PayHour'
			},
			{
				name : 'mealIntervalXMax'
			},
			{
				name : 'mealElapsedMin'
			},
			{
				name : 'mealElapsedMax'
			},
			{
				name : 'mealLateFlat'
			},
			{
				name : 'mealMissedFlat'
			}		
	
	]


});