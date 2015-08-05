/**
 * Batch - BatchFees detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchfees.BatchFeesController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.batch-batchfees-viewctrl'
		});
