/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.common.TaxTypeSearch' ],
	alias : 'viewmodel.system-nonsymmetrytax-taxtypesearch-viewmodel',
	stores : {
		/* vendor store declaration */
		taxTypeSearchList : {
			model : 'CapsPay.model.common.TaxTypeSearch',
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
		
		// for Vendor Combo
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