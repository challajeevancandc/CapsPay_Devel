/**
 * This class is the view model for the meal penalty rule detail view  of the application.
 * @author kshahu
 */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.rules.MPRules'],
    alias: 'viewmodel.rules-mprules-viewmodel',
	stores:{
		/*MP Rules store declaration*/
		mpRulesList:{
			model:'CapsPay.model.rules.MPRules',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url : 'mpRulesController/getMPRulesList',//CapsPay.util.Helper.getServicePath()+'MPRules.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'MPRules'
		            }
		        }
		},
		
		mpRulesEffectiveDateComboList : {
			//model : 'CapsPay.model.rules.OtRule',
			fields : [{name:'id',type : 'int'},{name : 'effectiveDate',type:'string'}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'mpRulesController/getMPRulesEfectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		intervalsList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"F"},
			      {"id":"2","value":"PR"},
			      {"id":"3","value":"PR+F"},
			      {"id":"4","value":"PR2X"},
			      {"id":"5","value":"PR3X"},
			      {"id":"6","value":"PAY1X"},
			      {"id":"7","value":"PAY15"},
			      {"id":"8","value":"PAY2X"},
			      {"id":"9","value":"PAY3X"}
			      ]
		},
		only1MealList:{
			fields : [ 'id', 'value' ],
			data:[
			      {"id":"1","value":"MC"},
			      {"id":"2","value":"NS"}
			        ]
		}
		/*declaration end*/
	}
});