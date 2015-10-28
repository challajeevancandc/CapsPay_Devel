/**
 * This class is the view model for the Batch view of inquiry section in main
 * app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.batch.BatchModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.inquiry-batch-viewmodel',
	requires : [ 'CapsPay.model.inquiry.Batch' ],
	stores : {
		batchList : {
			model : 'CapsPay.model.inquiry.Batch',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},

		// for Batch Status Combo
		batchStatusComboList : {
			fields : [ 'batchStatus', 'batchStatusDescription' ],
			data : [ {
				"batchStatus" : "*",
				"batchStatusDescription" : "Any status"
			}, {
				"batchStatus" : "Open",
				"batchStatusDescription" : "Open - In process"
			}, {
				"batchStatus" : "Invoiced",
				"batchStatusDescription" : "Invoiced"
			}
			// ...
			]
		}
	}

});