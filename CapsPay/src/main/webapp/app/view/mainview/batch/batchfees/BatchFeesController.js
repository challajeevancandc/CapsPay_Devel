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
			alias : 'controller.batch-batchfees-viewctrl',
			
			// On Grid Data selection populate detail form
			onGridRecordSelect : function(view, selectedRecord, item, index, event) {
				if (selectedRecord != undefined) {
					//Getting the current form object
					this.currentForm = this.lookupReference(this.getView().formReference);
					// load record in form
					this.currentForm.loadRecord(selectedRecord);
					// calling this mixin function to enable the toolbar
					// buttons like save/delete/duplicate
					this.enableButtonsOnRecordSelection(this.currentForm);
				}
			},
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('batchFeesForm');
				this.currentGrid = this.lookupReference('batchFeesGrid');
				var batchHeaderCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.batchId = batchHeaderCmb.getValue();
				
				if (this.lookupReference('feeTypeCombo').getSelectedRecord()) {
					formFieldValues.feeType = this.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
				}
				if(this.currentForm.isValid()){
					// update the record
					if (formFieldValues.batchFeeId != null && formFieldValues.batchFeeId != '') { 
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
					} else { // new record saving
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
					}
				}
			},
			populateFeeListBasedOnBatchId : function() {
				var me = this;
				var batchCmb = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
				var batchFeeListStore = me.getStore('batchFeeList');
				if (batchCmb.getValue()) {
					batchFeeListStore.getProxy().setExtraParams({
						'batchId' : batchCmb.getValue()
					});
					batchFeeListStore.load();
				}
			}
		});
