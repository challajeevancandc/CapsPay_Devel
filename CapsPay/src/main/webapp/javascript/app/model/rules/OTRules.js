Ext.define('CapsPay.model.rules.OTRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* ot rules model for grid store */
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'ruleName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'isStandardRule',
				type : 'int'
			},
			{
				name : 'isActive',
				type : 'int'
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

			/* ot rules header model */
			{
				name : 'idRuleLongDay',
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
				name : 'wkTot1x',
				type : 'float'
			},
			{
				name : 'wkTotCalcMethod',
				type : 'string'
			},
			{
				name : 'ruleCalcMethod',
				type : 'string'
			},
			{
				name : 'otCalcElapsed',
				type : 'int'
			},
			{
				name : 'goldCalcElapsed',
				type : 'int'
			},
			{
				name : 'wkTotDaysToCount',
				type : 'string'
			},
			{
				name : 'wkTotIncludeTravel',
				type : 'int'
			},
			{
				name : 'dailyUnpaidTravel',
				type : 'float'
			},
			{
				name : 'default100X',
				type : 'float'
			},
			{
				name : 'default150X',
				type : 'float'
			},
			{
				name : 'default200X',
				type : 'float'
			},
//			{
//				name : 'prevWkConsecDays',
//				type : 'int'
//			},
//			{
//				name : 'sundayIsDay7',
//				type : 'int'
//			},
			
			
			/* ot rules details model */
			{
				name : 'dayCode',
				type : 'string'
			},
			{
				name : 'r1100x',
				type : 'float'
			},
			{
				name : 'r2150x',
				type : 'float'
			},
			{
				name : 'r3200x',
				type : 'float'
			},
			{
				name : 'r4Mult',
				type : 'int'
			},
			{
				name : 'r4Hours',
				type : 'float'
			},
			{
				name : 'r5Mult',
				type : 'int'
			},
			{
				name : 'r5Hours',
				type : 'float'
			},
			{
				name : 'r6Mult',
				type : 'int'
			},
			{
				name : 'r6Hours',
				type : 'float'
			},
			{
				name : 'r7Mult',
				type : 'int'
			},
			{
				name : 'r7Hours',
				type : 'float'
			},
			{
				name : 'r8Mult',
				type : 'int'
			},
			{
				name : 'r8Hours',
				type : 'float'
			},
			{
				name : 'goldTimeAfter',
				type : 'float'
			},
			{
				name : 'goldTimeRound1stHour',
				type : 'int'
			},
//			{
//				name : 'gold_time_meal_ded_ind',
//				type : 'string'
//			},
			{
				name : 'applyOTCeiling',
				type : 'int'
			},
			{
				name : 'midnightChangeIn',
				type : 'int'
			},
			{
				name : 'midnightChangeOut',
				type : 'int'
			},
			{
				name : 'pastMidnightPercent',
				type : 'float'
			},
			{
				name : 'travelMinMult',
				type : 'int'
			},
			{
				name : 'travelMaxMult',
				type : 'int'
			},
			{
				name : 'travelIncludedInMinCall',
				type : 'int'
			},
			{
				name : 'otPremium',
				type : 'float'
			},
			{
				name : 'travelOutsideMcCountsToGold',
				type : 'int'
			},
			{
				name : 'shortWeekProrationPercent',
				type : 'float'
			}
			
	
	]

});