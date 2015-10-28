Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OtLongDayRuleModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.OtLongDayRule' ],
	alias : 'viewmodel.rules-otlongdayrule-viewmodel',
	stores : {
		/* OT Long Day Rules store declaration */
		otLongDayRuleList : {
			model : 'CapsPay.model.rules.OtLongDayRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'otLongDayRuleController/getOTLongDayRuleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		otLongDayRuleEfectiveDateComboList : {
			fields : [{name:'id',type : 'int'},{name : 'effectiveDate',type:'string'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'otLongDayRuleController/getOtLongDayRuleEfectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		longDayPenaltyComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "1",
				"value" : "1X"
			}, {
				"id" : "2",
				"value" : "2X"
			}, {
				"id" : "3",
				"value" : "3X"
			}, {
				"id" : "4",
				"value" : "PR"
			}, {
				"id" : "5",
				"value" : "MC"
			}, {
				"id" : "6",
				"value" : "GUAR"
			}, {
				"id" : "7",
				"value" : "None"
			} ]
		},
		dayTypeComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "1",
				"value" : "Hour"
			}, {
				"id" : "2",
				"value" : "Day"
			}, {
				"id" : "3",
				"value" : "Day/2"
			}, {
				"id" : "4",
				"value" : "Day/4"
			} ]
		}
	/* declaration end */
	}
});