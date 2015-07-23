Ext.define('CapsPay.model.rules.OTRules', {
	extend : 'Ext.data.Model',
	fields : [
			/* ot rules model for grid store */
			{
				name : 'id'
			},
			{
				name : 'ruleName'
			},
			{
				name : 'description'
			},
			{
				name : 'isStandardRule'
			},
			{
				name : 'isActive'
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

			/* ot rules header model */
			{
				name : 'idRuleLongDay'
			},
			{
				name : 'effectiveDate'
			},
			{
				name : 'wkTot1x'
			},
			{
				name : 'wkTotCalcMethod'
			},
			{
				name : 'ruleCalcMethod'
			},
			{
				name : 'otCalcElapsed'
			},
			{
				name : 'goldCalcElapsed'
			},
			{
				name : 'wkTotDaysToCount'
			},
			{
				name : 'wkTotIncludeTravel'
			},
			{
				name : 'dailyUnpaidTravel'
			},
			{
				name : 'default100X'
			},
			{
				name : 'default150X'
			},
			{
				name : 'default200X'
			},
//			{
//				name : 'prevWkConsecDays'
//			},
//			{
//				name : 'sundayIsDay7'
//			},
			
			
			/* ot rules details model */
			{
				name : 'dayCode'
			},
			{
				name : 'r1100x'
			},
			{
				name : 'r2150x'
			},
			{
				name : 'r3200x'
			},
			{
				name : 'r4Mult'
			},
			{
				name : 'r4Hours'
			},
			{
				name : 'r5Mult'
			},
			{
				name : 'r5Hours'
			},
			{
				name : 'r6Mult'
			},
			{
				name : 'r6Hours'
			},
			{
				name : 'r7Mult'
			},
			{
				name : 'r7Hours'
			},
			{
				name : 'r8Mult'
			},
			{
				name : 'r8Hours'
			},
			{
				name : 'goldTimeAfter'
			},
			{
				name : 'goldTimeRound1stHour'
			},
//			{
//				name : 'gold_time_meal_ded_ind'
//			},
			{
				name : 'applyOTCeiling'
			},
			{
				name : 'midnightChangeIn'
			},
			{
				name : 'midnightChangeOut'
			},
			{
				name : 'pastMidnightPercent'
			},
			{
				name : 'travelMinMult'
			},
			{
				name : 'travelMaxMult'
			},
			{
				name : 'travelIncludedInMinCall'
			},
			{
				name : 'otPremium'
			},
			{
				name : 'travelOutsideMcCountsToGold'
			},
			{
				name : 'shortWeekProrationPercent'
			}
			
	
	]

});