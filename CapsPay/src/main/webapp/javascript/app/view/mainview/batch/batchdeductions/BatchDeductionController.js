/**
 * Batch - Batch deduction detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeductionController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-batchdeduction-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					requires : [ 'CapsPay.view.mainview.batch.batchdeductions.VendorSearchWin' ],
					openVendorSearchWinFromBatchDeduction : function(btn) {
						// To Open the vendor search window
						Ext.create('CapsPay.view.mainview.batch.batchdeductions.VendorSearchWin');
					}
				});
