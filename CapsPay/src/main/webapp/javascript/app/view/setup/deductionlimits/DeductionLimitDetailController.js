/**
 * Admin's setup - Deduction Limit detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.deductionlimits.DeductionLimitDetailController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.setupdeductionlimitdetailctrl',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFn' ],
			onDeductionLimitSelect : function(view, selectedRecord, item,
					index, event) {
				if (selectedRecord != undefined) {
					// Getting the form Object
					var deductionLimitForm = this
							.lookupReference('setupdeductionlimitform');
					deductionLimitForm.loadRecord(selectedRecord);
					// calling this mixin function to enable the toolbar buttons
					// like
					// save/delete/duplicate
					this.enableButtonsOnRecordSelection(deductionLimitForm);
				}
			}
		});
