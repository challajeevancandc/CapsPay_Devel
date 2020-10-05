/**
 * This class is the view model for the ConsecDayRules view of the application.
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.sohrules.SOHRuleModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.SOHRule'],
	alias : 'viewmodel.rules-sohrules-viewmodel',
	stores : {
		/* Consec Day Rules store declaration */
		sohRuleList : {
			model : 'CapsPay.model.rules.SOHRule',
			autoDestroy : true,
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'sohRulesController/getSOHRuleList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		sohRuleEfectiveDateComboList : {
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
				url : 'sohRulesController/getSOHRuleEfectiveDateComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		location : {
			fields : ['locationCode', 'description'],
			data : [{
				"locationCode" : "NY",
				"description" : "NY - NEW YORK"
			}, {
				"locationCode" : "NYC",
				"description" : "NYC - NEW YORK - NEW YORK CITY ONLY(5 BOROUGHS)"
			}]
		},
		locationCodeList : {
			model : 'CapsPay.model.system.Location',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'locationController/getLocationComboList',
				extraParams : {
					filterParam : 'US'
				},
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		}
	/* declaration end */
	}
});