/**
 * Admin's setup - Over Head Type detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.overheadtype.OverHeadTypeDetailController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.setupoverheadtypedetailctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					
					initViewModel:function(viewModel){
						var store=viewModel.getStore('setupOverheadTypeList');
						var eorCmb=Ext.ComponentQuery.query('#eorListCmbId')[0];
						if(eorCmb){
							store.getProxy().setExtraParams({'ideor':eorCmb.getValue()});
							store.load();
						}
						
					},
					
					onSaveBtnClick : function(btn) {
						debugger;
						this.currentForm = this.lookupReference(this.getView().formReference);
						var eorCmb = Ext.ComponentQuery.query('#eorListCmbId')[0];
						var formFieldValues = this.currentForm.getValues();
						formFieldValues.ideor = eorCmb.getValue();
						//Mixin - function to save the form
						if (formFieldValues.id != null && formFieldValues.id != '') { // update the record
							this.saveFormDetails(this.lookupReference(this.getView().gridReference),
									this.currentForm, formFieldValues, true);
						} else { // new record saving
							this.saveFormDetails(this.lookupReference(this.getView().gridReference),
									this.currentForm, formFieldValues, false);
						}
					}
					/*// initialization of view controller
					init : function(view) {
						// Getting the form reference
						this.currentForm = this.lookupReference('setupoverheadtypeform');
						// Getting the Grid reference
						this.currentGrid = this.lookupReference('overheadTypeGrid');
					},

					// Reseting the form
					onClearBtnClick : function(btn) {
						this.resetFormFields(this.currentForm);
					},

					// Saving/Updating the form
					onSaveBtnClick : function(btn) {
						var formFieldValues = this.currentForm.getValues();
						if (formFieldValues.id != null
								&& formFieldValues.id != '') { // update the
																// record
							this.saveFormDetails(this.currentGrid,
									this.currentForm, formFieldValues, true);
						} else { // new record saving
							this.saveFormDetails(this.currentGrid,
									this.currentForm, formFieldValues, false);
						}

					},

					// Deleting the form
					onDeleteBtnClick : function(btn) {
						this.deleteFormDetails(this.currentGrid,
								this.currentForm, this.currentForm.getValues());
					},

					// Refreshing the grid data
					onRefreshBtnClick : function(btn) {
						this.reloadGrid(this.currentGrid, this.currentForm);
					},

					// On Grid Data selection
					onOverHeadTypeSelect : function(view,
							selectedRecord, item, index, event) {
						if (selectedRecord != undefined) {
							// load record in form
							this.currentForm.loadRecord(selectedRecord);
							// calling this mixin function to enable the toolbar
							// buttons like save/delete/duplicate
							this.enableButtonsOnRecordSelection(this.currentForm);
						}
					}*/

				/*
				 * onOverHeadTypeSelect : function(view, selectedRecord,
				 * item, index, event) { if (selectedRecord != undefined) { //
				 * Getting the form Object var deductionLimitForm = this
				 * .lookupReference('setupoverheadtypeform');
				 * deductionLimitForm.loadRecord(selectedRecord); // calling
				 * this mixin function to enable the toolbar buttons // like //
				 * save/delete/duplicate
				 * this.enableButtonsOnRecordSelection(deductionLimitForm); } }
				 */
				});
