/**
 * This class is the view model for the Batches view of project section in main
 * app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.project-batches-viewmodel',
	requires : [ 'CapsPay.model.project.Batches' ],
	stores : {
		batchesList : {
			model : 'CapsPay.model.project.Batches',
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
		// for Batch Status Combo list
		batchStatusList : {
			fields : [ 'id', 'value' ],
			data : [ {
				"id" : "*",
				"value" : "* - Show batches in any status"
			}, {
				"id" : "Open",
				"value" : "Open - In process"
			}, {
				"id" : "Completed",
				"value" : "Input Complete - All timecards entered"
			}, {
				"id" : "Submitted",
				"value" : "Submitted to CAPS - Sent to CAPS by client "
			}, {
				"id" : "Approved",
				"value" : "Review Complete - Waiting to process checks"
			}, {
				"id" : "Sent",
				"value" : "Imported - Sent to process checks"
			}, {
				"id" : "Pre-Invoiced",
				"value" : "Pre-Invoiced - GTN run and fees calculated"
			}, {
				"id" : "Invoiced",
				"value" : "Invoiced - finalized but checks not printed"
			}, {
				"id" : "Invoiced-cp",
				"value" : "Invoiced-cp - Invoiced and checks printed"
			}, {
				"id" : "Sent to GL",
				"value" : "Sent to GL - Sent to Accounting / GL"
			}, {
				"id" : "InReview",
				"value" : "In Review"
			}
			// ...
			]
		}
	}

});