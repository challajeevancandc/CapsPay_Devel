Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.OtRule',
			'CapsPay.model.rules.OtLongDayRule' ],
	alias : 'viewmodel.rules-otrules-viewmodel',
	stores : {
		/* OT Rules store declaration */
		otRuleList : {
			model : 'CapsPay.model.rules.OtRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'otRulesController/getOtRuleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		otRuleEffectiveDateComboList : {
			//model : 'CapsPay.model.rules.OtRule',
			fields : [{name:'id',type : 'int'},{name : 'effectiveDate',type:'string'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'otRulesController/getOtRuleEfectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},

		// for Rule Calc Method List
		ruleCalcComboList : {
			fields : [ 'ruleCalcMethod', 'ruleCalcDescription' ],
			data : [
					{
						"ruleCalcMethod" : "Grid",
						"ruleCalcDescription" : "Standard OT rule calc, using only the grids"
					},
					{
						"ruleCalcMethod" : "Com-DGA",
						"ruleCalcDescription" : "Commercial - Special OT calc methods"
					},
					{
						"ruleCalcMethod" : "Jr-DGA",
						"ruleCalcDescription" : "UPM, Assistant or Associate Dirs - Special OT calc methods"
					},
					{
						"ruleCalcMethod" : "Oth-DGA",
						"ruleCalcDescription" : "Non-Commercial - Special OT calc methods"
					}
			// ...
			]
		},

		// for Week-total Calc Method List
		weekTotalComboList : {
			fields : [ 'weekTotalCalcMethod', 'weekTotalDescription' ],
			data : [
					{
						"weekTotalCalcMethod" : "1x",
						"weekTotalDescription" : "Check the max hours per week against a sum of straight-time hours paid"
					},
					{
						"weekTotalCalcMethod" : "1xWrk",
						"weekTotalDescription" : "Check the max hours per week against a sum of straight-time hours worked"
					},
					{
						"weekTotalCalcMethod" : "ALL",
						"weekTotalDescription" : "Check the max hours per week against a sum of all hours paid"
					},
					{
						"weekTotalCalcMethod" : "ALLWk",
						"weekTotalDescription" : "Check the max hours per week against a sum of all hours worked"
					},
					{
						"weekTotalCalcMethod" : "SAG7D",
						"weekTotalDescription" : "Add Weekly OT after subtracting any Daily OT"
					},
					{
						"weekTotalCalcMethod" : "DST7D",
						"weekTotalDescription" : "Distribute Weekly OT hours across days"
					}
			// ...
			]
		},

		// for days To Count Method List
		daysToCountComboList : {
			fields : [ 'weekTotalDaysToCount',
					'weekTotalDaysCountDescription' ],
			data : [
					{
						"weekTotalDaysToCount" : "DY1-5",
						"weekTotalDaysCountDescription" : "Count Days 1 through 5"
					},
					{
						"weekTotalDaysToCount" : "DY1-6",
						"weekTotalDaysCountDescription" : "Count Days 1 through 6"
					},
					{
						"weekTotalDaysToCount" : "ALL",
						"weekTotalDaysCountDescription" : "Count all Days"
					},
					{
						"weekTotalDaysToCount" : "ALLWD",
						"weekTotalDaysCountDescription" : "Count all Work Days"
					}
			// ...
			]
		},

		// OTLongDayRules combo list
		otLongDayRulesComboList : {
			model : 'CapsPay.model.rules.OtLongDayRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'otLongDayRuleController/getOtLongDayRuleComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	/* declaration end */
	}
});