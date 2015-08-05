/**
 * This class is the view model for the overtime long day view of the
 * application.
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OTLongDayRuleModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.OTLongDayRule' ],
	alias : 'viewmodel.rules-otlongdayrule-viewmodel',
	stores : {
		/* OT Long Day Rules store declaration */
		otLongDayRuleList : {
			model : 'CapsPay.model.rules.OTLongDayRule',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath()
						+ 'LongDayRules.json',
				reader : {
					type : 'json',
					rootProperty : 'LongDayRules'
				}
			}
		},
		longDayPenaltyList : {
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
		dayTypeList : {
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