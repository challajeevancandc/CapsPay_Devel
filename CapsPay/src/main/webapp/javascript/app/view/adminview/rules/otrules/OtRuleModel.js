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
		ruleCalcList : {
			fields : [ 'ruleCalcValue', 'ruleCalcDescription' ],
			data : [
					{
						"ruleCalcValue" : "Grid",
						"ruleCalcDescription" : "Standard OT rule calc, using only the grids"
					},
					{
						"ruleCalcValue" : "Com-DGA",
						"ruleCalcDescription" : "Commercial - Special OT calc methods"
					},
					{
						"ruleCalcValue" : "Jr-DGA",
						"ruleCalcDescription" : "UPM, Assistant or Associate Dirs - Special OT calc methods"
					},
					{
						"ruleCalcValue" : "Oth-DGA",
						"ruleCalcDescription" : "Non-Commercial - Special OT calc methods"
					}
			// ...
			]
		},

		// for Week-total Calc Method List
		weekTotalList : {
			fields : [ 'weekTotalValue', 'weekTotalDescription' ],
			data : [
					{
						"weekTotalValue" : "1x",
						"weekTotalDescription" : "Check the max hours per week against a sum of straight-time hours paid"
					},
					{
						"weekTotalValue" : "1xWrk",
						"weekTotalDescription" : "Check the max hours per week against a sum of straight-time hours worked"
					},
					{
						"weekTotalValue" : "ALL",
						"weekTotalDescription" : "Check the max hours per week against a sum of all hours paid"
					},
					{
						"weekTotalValue" : "ALLWk",
						"weekTotalDescription" : "Check the max hours per week against a sum of all hours worked"
					},
					{
						"weekTotalValue" : "SAG7D",
						"weekTotalDescription" : "Add Weekly OT after subtracting any Daily OT"
					},
					{
						"weekTotalValue" : "DST7D",
						"weekTotalDescription" : "Distribute Weekly OT hours across days"
					}
			// ...
			]
		},

		// for days To Count Method List
		daysToCountList : {
			fields : [ 'daysToCountValue',
					'daysToCountDescription' ],
			data : [
					{
						"daysToCountValue" : "DY1-5",
						"daysToCountDescription" : "Count Days 1 through 5"
					},
					{
						"daysToCountValue" : "DY1-6",
						"daysToCountDescription" : "Count Days 1 through 6"
					},
					{
						"daysToCountValue" : "ALL",
						"daysToCountDescription" : "Count all Days"
					},
					{
						"daysToCountValue" : "ALLWD",
						"daysToCountDescription" : "Count all Work Days"
					}
			// ...
			]
		},

		// OTLongDayRules combo list
		otLongDayRulesList : {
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