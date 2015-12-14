/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchVendorSearchWindowModel',
		{
			extend : 'Ext.app.ViewModel',
			requires : [ 'CapsPay.model.common.Vendor' ],
			alias : 'viewmodel.batch-batchdeductions-batchvendorsearch-viewmodel',
			stores : {
				/* vendor store declaration */
				vendorSearchList : {
					model : 'CapsPay.model.common.Vendor',
					autoLoad : false,
					autoDestroy : true,
					proxy : {
						type : 'ajax',
						url : 'vendorController/getVendorList',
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
						"id" : "vendorNumber",
						"value" : "Vendor Number"
					}, {
						"id" : "vendorName",
						"value" : "Vendor Name"
					}
					]
				}
			/* declaration end */
			}
		});