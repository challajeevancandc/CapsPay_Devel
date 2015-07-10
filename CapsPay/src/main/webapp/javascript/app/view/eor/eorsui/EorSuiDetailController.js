/**
 * Eor - Eor SUI detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.eor.eorsui.EorSuiDetailController',
		{
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.eor-suidetail-viewctrl',

			// For year combo store
			onYearViewRender : function() {
				var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
				var store = this.getStore('yearList');
				// load cost group combo based on eor selection header combo
				Helper.getStoreRecordsBasedUponId(store, eorCmb);
			},

			onYearSelect : function(cmb, rec, eOpts) {
				// reload eor sui list based upon year
				var store = this.getStore('eorSuiList');
				var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
				if (eorCmb) {
					store.getProxy().setExtraParams({
						'ideor' : eorCmb.getValue(),
						'year' : cmb.getValue()
					});
					store.load();
				}
				// reload eor sui list based upon year
				// Helper.getStoreRecordsBasedUponId(store, cmb);
				// Searching the save button
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
						this.getView())[0];
				if (saveBtn) {
					// enabling save button
					saveBtn.setDisabled(false);
				}
			},

			// overriding save functionality
			onSaveBtnClick : function(btn) {
				this.currentForm = this.lookupReference('eorSuiForm');
				var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
				var formFieldValues = this.currentForm.getValues();
				formFieldValues.year = this
						.lookupReference('gridEorSuiYearCmb').getValue();
				formFieldValues.ideor = eorCmb.getValue();
				// Mixin - function to save the form
				if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
					this.saveFormDetails(this.lookupReference('eorSuiGrid'),
							this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.lookupReference('eorSuiGrid'),
							this.currentForm, formFieldValues, false);
				}
			},
			/*
			 * used this viewmodel initialization function to disable the save
			 * button when viewmodel is initializing
			 */
			initViewModel : function(viewModel) {
				var saveBtn = Ext.ComponentQuery.query('button[text="Save"]',
						this.getView())[0];
				if (saveBtn != undefined)
					saveBtn.setDisabled(true);
			},
			// Reseting the form
			onClearBtnClick : function(btn) {
				this.resetFormFields(this.lookupReference('eorSuiForm'));
				this.lookupReference('fileUpload').hide();
			},
			onExportBtnClick : function(btn) {
				// export code will go here
			},
			onImportBtnClick : function(btn) {
				// import code will go here
				this.lookupReference('fileUpload').show();
			},
			onUploadBtnClick : function(btn) {
				alert('btn click');
			}
		});
