/**
 * view controller of setup's contract-union-benefitgroup detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractunionbenefits.ContractUnionBenefitDetailController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.setup-contractunionbenefit-viewctrl',
					
					onBenefitGroupSelect : function(field, newValue,
							oldValue) {
						this.lookupReference('refDescription').setValue(
								field.getSelectedRecord().get('description'));
					},


					onContractSelect : function(cmb, rec, eOpts) {
						var store = this.getStore('setupContractUnionLocals');
						// reload records based upon id selection
						Helper.getStoreRecordsBasedUponId(store, cmb);
						var selectedContractId = this.lookupReference(
								'gridContractUnionBenefitCmb').getValue();
						// this.lookupReference('relatedContractId').setValue(selectedContractId);
						// Searching the save button
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', cmb.up('tabpanel')
										.getActiveTab())[0];
						if (saveBtn) {
							// enabling save button
							saveBtn.setDisabled(false);
						}
					},
					// used this viewmodel initialization function to disable the save
					// button when
					// viewmodel is
					// initializing
					initViewModel : function(viewModel) { 
						var saveBtn = Ext.ComponentQuery.query(
								'button[text="Save"]', this.getView())[0];
						if (saveBtn != undefined)
							saveBtn.setDisabled(true);
					}
				});
