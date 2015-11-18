/**
 * Admin's rules - Rest Violation Rule Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.rules-restviolationruleassignment-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					
					onRestViolationRuleSelect : function(field, newValue, oldValue) {
						this.lookupReference('dspDescription').setValue(field.getSelectedRecord().get('description'));
					},
					onContractNameSelect : function(cmb, rec, eOpts) {
						var me = this;
						var contractNameCmb = this.lookupReference('contractComboForRVRuleAssignment');
						//var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
//						this.lookupReference('txtContractType').setValue(rec.get('contractType'));
						var unionLocalStore = this.getStore('contractUnionComboListByContractId');
						var store = this.getStore('restViolationRuleAssignmentList');
						
						if (contractNameCmb.getValue()) {
							// To populate Union Local Combo based on contractID
							unionLocalStore.getProxy().setExtraParams({
								'contractId' : contractNameCmb.getValue()
							});
							unionLocalStore.load();
							
							store.getProxy().setExtraParams({
								'contractId' : contractNameCmb.getValue()
								//,'clientId' : clientCmb.getValue()
							});
							store.load();
							me.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
							//Searching the save button
							var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
							if (saveBtn) {
								//enabling save button
								saveBtn.setDisabled(false);
							}
						}
					},
					populateWorkZone : function(contractType) {
						var workZoneStore = this.getStore('workZoneComboList');
						if (contractType) {
							// To populate WORK zone List based on UnionLocalId and contractType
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
							// To populate Contract Union Schedule List based on UnionLocalId
							contractUnionScheduleStore.getProxy().setExtraParams({
								'contractUnionId' : contractUnionCmb.getValue()
							});
							contractUnionScheduleStore.load();
						}
					},
					onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
						var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
						var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
						
						if (contractUnionScheduleCmb.getValue()) {
							// To populate Contract Union Schedule Occupation List based on scheduleId
							contractUnionScheduleOccStore.getProxy().setExtraParams({
								'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
							});
							contractUnionScheduleOccStore.load();
						}
					},
					onSaveBtnClick : function(btn) {
						this.currentForm = this.lookupReference('restViolationRuleAssignmentForm');
						this.currentGrid = this.lookupReference('restViolationRuleAssignmentGrid');

						var contractId = this.lookupReference('contractComboForRVRuleAssignment').getValue();
						var formFieldValues = this.currentForm.getValues();
						formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
						formFieldValues.scheduleName = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
						formFieldValues.occupationCode = this.lookupReference('scheduleOccupationCmb').getRawValue();
						formFieldValues.ruleName = this.lookupReference('restViolationRulecmb').getRawValue();
						formFieldValues.contractId = contractId;
						if(this.currentForm.isValid() && this.isValidContent()) {
							// update the record
							if (formFieldValues.restViolationRuleAssignmentId != null && formFieldValues.restViolationRuleAssignmentId != '') {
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
