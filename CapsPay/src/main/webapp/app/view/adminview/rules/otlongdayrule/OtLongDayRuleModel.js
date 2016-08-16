Ext.define('CapsPay.view.adminview.rules.otlongdayrule.OtLongDayRuleModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.OtLongDayRule'],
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
			fields : [{
				name : 'id',
				type : 'int'
			}, {
				name : 'effectiveDate',
				type : 'string'
			}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'otLongDayRuleController/getOtLongDayRuleEfectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});