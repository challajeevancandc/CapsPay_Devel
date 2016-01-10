/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.common.TaxType' ],
	alias : 'viewmodel.system-nonsymmetrytax-taxtypesearch-viewmodel',
	stores : {
		/* tax type store declaration */
		taxTypeSearchList : {
			model : 'CapsPay.model.common.TaxType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'taxTypeController/getTaxTypeSearchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// for tax type Combo
		taxtypeComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "tax_type",
				"value" : "Tax Type"
			}, {
				"id" : "description",
				"value" : "Description"
			}
			// ...
			]
		}
	/* declaration end */
	}
});