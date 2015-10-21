/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.rules.fringerulelines.VendorSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.common.Vendor' ],
	alias : 'viewmodel.rules-fringerulelines-vendorsearch-viewmodel',
	stores : {
		/* vendor store declaration */
		vendorSearchList : {
			model : 'CapsPay.model.common.Vendor',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'fringeRuleLinesController/getVendorList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		// for Vendor Combo
		vendorComboList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "amVendorNo",
				"value" : "Vendor Number"
			}, {
				"id" : "vendorName",
				"value" : "Vendor Name"
			}
			// ...
			]
		}
	/* declaration end */
	}
});