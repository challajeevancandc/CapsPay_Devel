/**
 * Admin's setup - Futa Credit Reduction detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.futacreditreduction.FutaCreditReductionDetailController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.setupfutacreditreductiondetailctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

				/*
				 * onFutaCreditReductionSelect : function(view, selectedRecord,
				 * item, index, event) { if (selectedRecord != undefined) { //
				 * Getting the form Object var deductionLimitForm = this
				 * .lookupReference('setupfutacreditreductionform');
				 * deductionLimitForm.loadRecord(selectedRecord); // calling
				 * this mixin function to enable the toolbar buttons // like //
				 * save/delete/duplicate
				 * this.enableButtonsOnRecordSelection(deductionLimitForm); } }
				 */
				});
