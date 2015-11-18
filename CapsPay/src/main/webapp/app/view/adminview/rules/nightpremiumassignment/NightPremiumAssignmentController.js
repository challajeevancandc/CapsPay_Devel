/**
 * Admin's rules - Night Premium Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.rules-nightpremiumassignment-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

					onNightPremiumRuleSelect : function(field, newValue,oldValue) {
						this.lookupReference('nightPremiumRuleDescription').setValue(field.getSelectedRecord().get('ruleName'));
					},

					onContractSelect : function(cmb, rec, eOpts) {
						var contractNameCmb = this.lookupReference('gridNightPremiumContractCmb');
						var unionLocalStore = this.getStore('contractUnionComboListByContractId');
						var prodFeeStore = this.getStore('nightPremiumAssignmentList');

						if (contractNameCmb.getValue()) {
							// To populate Union Local Combo based on contractID
							unionLocalStore.getProxy().setExtraParams ({
								'contractId' : contractNameCmb.getValue()
							});
							unionLocalStore.load();

							// To get min call setup list based on contractID
							prodFeeStore.getProxy().setExtraParams({
								'contractId' : contractNameCmb.getValue()
							});
							prodFeeStore.load();
							 me.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
							// Searching the save button
							var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
							if (saveBtn) {
								// enabling save button
								saveBtn.setDisabled(false);
							}
						}
					},
					populateWorkZone : function(contractType) {
						var workZoneStore = this.getStore('workZoneComboList');
						if (contractType) {
							// To populate WORK zone List based on UnionLocalId
							// and contractType
							workZoneStore.getProxy().setExtraParams({
								'contractType' : contractType,
								'unionLocalId' : 0
							});
							workZoneStore.load();
						}
					},

					onContractUnionLocalSelect : function(cmb, rec, eOpts) {
						var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
						var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');

						if (contractUnionCmb.getValue()) {
							// To populate Contract Union Schedule List based on
							// UnionLocalId
							contractUnionScheduleStore.getProxy().setExtraParams(
											{
												'contractUnionId' : contractUnionCmb.getValue()
											});
							contractUnionScheduleStore.load();
						}
					},
					onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
						var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
						var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');

						if (contractUnionScheduleCmb.getValue()) {
							// To populate Contract Union Schedule Occupation
							// List based on scheduleId
							contractUnionScheduleOccStore.getProxy().setExtraParams(
											{
												'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
											});
							contractUnionScheduleOccStore.load();
						}
					},
					onDayTypeSelect : function(cmb, rec, eOpts) {
						// var dayTypeCmb = this.lookupReference('dayTypeCmb');
						var workStatusStore = this.getStore('dayTypeStatusComboList');
						var dayTypeCmb = this.lookupReference('dayTypeCmb');
						var contractType = this.lookupReference('txtContractType');
						if (contractType) {
							// To populate WORK zone List based on UnionLocalId
							// and contractType
							workStatusStore.getProxy().setExtraParams({
								'contractType' : contractType.getValue(),
								'workStatus' : dayTypeCmb.getValue()
							});
							workStatusStore.load();
						}
					},
					
					// saving/updating the form
					onSaveBtnClick : function(btn) {
						this.currentForm = this.lookupReference('nightPremiumAssignmentForm');
						this.currentGrid = this.lookupReference('nightPremiumAssignmentGrid');

						var contractId = this.lookupReference('gridNightPremiumContractCmb').getValue();
						var formFieldValues = this.currentForm.getValues();
						formFieldValues.contractId = contractId;
						formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
						formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
						formFieldValues.occupationCode = this.lookupReference('scheduleOccupationCmb').getRawValue();
						formFieldValues.ruleName = this.lookupReference('nightPremiumRuleCmb').getRawValue();
						if(this.currentForm.isValid() && this.isValidContent()) {
							// update the record
							if (formFieldValues.nightPremiumAssignmentId != null&& formFieldValues.nightPremiumAssignmentId != '') {
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
							} else { // new record saving
								this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
							}
						}
					},
					
					isValidContent : function(){
						if(this.lookupReference('scheduleOccupationCmb').getRawValue().trim().length > 0){
							if((this.lookupReference('contractUnoinLocalCmb').getRawValue().length < 0) || (this.lookupReference('contractUnoinScheduleCmb').getRawValue().length < 0)) {
								Helper.showMessage('Error','If you select an occ code, you must select both the union and schedule before saving.',null,Ext.MessageBox.ERROR);
								return false;
							}
						}
						return true;
					},
					
					// used this viewmodel initialization function to disable the save
					// button when viewmodel is initializing
					initViewModel : function(viewModel) {
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
						if (saveBtn != undefined)
							saveBtn.setDisabled(true);
					}

				});
