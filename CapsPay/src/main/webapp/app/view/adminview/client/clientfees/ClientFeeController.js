/**
 * Client - Client Fee detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.client-clientfee-viewctrl',
			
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
				this.currentForm = this.lookupReference('clientFeeForm');
				this.currentGrid = this.lookupReference('clientFeeGrid');
				var clientHeaderCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.clientId = clientHeaderCmb.getValue();
				formFieldValues.feeType = this.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
				if(this.currentForm.isValid()){
					// update the record
					if (formFieldValues.clientFeeId != null && formFieldValues.clientFeeId != '') { 
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
					} else { // new record saving
						this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
					}
				}
			},
			populateFeeListBasedOnClient : function() {
				var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
				var clientFeeListStore = this.getStore('clientFeeList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(clientFeeListStore, clientCmb);
			}
		});
