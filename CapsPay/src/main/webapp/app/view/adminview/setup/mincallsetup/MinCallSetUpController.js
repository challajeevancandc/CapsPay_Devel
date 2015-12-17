/**
 * view controller of setup's min call set up detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.mincallsetup.MinCallSetUpController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-mincallsetup-viewctrl',
	
	getMinimumCallSetupListByContractId : function() {
		var contractCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var minimumCallSetupListStore = this.getStore('minCallSetUpList');
		// load minimum call setup list
		Helper.getStoreRecordsBasedUponId(minimumCallSetupListStore, contractCmb);
	},
	
	onContractSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore();
		var contractNameCmb = me.lookupReference('mincalsetupContractNameCmb');
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		var store = me.getStore('minCallSetUpList');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records,operation,success){
				if(success){
					if(unionLocalStore.getCount() == 1){
						me.lookupReference('contractUnoinLocalCmb').select(unionLocalStore.getAt(0));
						
					}
				}
			});
			// To get min call setup list based on contractID
			store.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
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
	loadMincallSetupList : function(isGridListReload) {
		var me = this;
		me.clearComboStore(true, true, true, true);
		var contractNameCmb = this.lookupReference('mincalsetupContractNameCmb');
		if (contractNameCmb.getSelectedRecord())
		this.lookupReference('txtContractType').setValue(contractNameCmb.getSelectedRecord().get('contractType'));
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		var store = this.getStore('minCallSetUpList');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			
			unionLocalStore.load(function(records,operation,success) {
				if (success) {
					if (unionLocalStore.getCount() == 1) {
						var selectedRecord = unionLocalStore.getAt(0);
						var unionCombo = me.lookupReference('contractUnoinLocalCmb');
						unionCombo.select(selectedRecord);
						unionCombo.fireEvent('select',unionCombo,selectedRecord);
					}
				}
			});
			
			if (isGridListReload) {
				store.removeAll();
				store.getProxy().setExtraParams({
					'contractId' : contractNameCmb.getValue()
				});
				store.load();
			}
			
			me.populateWorkZone(contractNameCmb.getSelectedRecord().get('contractType'));
			// Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
			var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
			if (refreshBtn) {
				// enabling refresh button
				refreshBtn.setDisabled(false);
			}
		}
		
	},
	
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.loadMincallSetupList(false);
		me.resetFormFields(me.lookupReference('minCallSetUpForm'));
	},
	clearComboStore : function() {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		unionLocalStore.removeAll();
		me.lookupReference('contractUnoinLocalCmb').clearValue();
		//me.lookupReference('contractUnoinLocalCmb').setValue('');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		contractUnionScheduleStore.removeAll();
		me.lookupReference('contractUnoinScheduleCmb').clearValue();
		//me.lookupReference('contractUnoinScheduleCmb').setValue('');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		contractUnionScheduleOccStore.removeAll();
		me.lookupReference('occupationCodeCmb').clearValue();
		//me.lookupReference('contractUnoinScheduleOccupationCmb').setValue('');
		var workZoneStore = me.getStore('workZoneComboList');
		workZoneStore.removeAll();
		me.lookupReference('workZoneCmb').clearValue();
		//me.lookupReference('workZoneCmb').setValue('');
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			this.selectedGridRecord = selectedRecord;
			//Getting the current form object
			this.currentForm = this.lookupReference('minCallSetUpForm');
			// load dependent combo and record in form
			this.loadDependentComboStore(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	populateWorkZone : function(contractType) {
//		var contractType = this.lookupReference('dspContractType');
//		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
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
/*	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		var contractUnionCmb = me.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records,operation,success){
				if(success){
					if(contractUnionScheduleStore.getCount() == 1){
						me.lookupReference('contractUnoinScheduleCmb').select(contractUnionScheduleStore.getAt(0));
						
					}
				}
			}
			);
		}
	},*/
	
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, true, true, false);
		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records,operation,success) {
				if (success) {
					if (contractUnionScheduleStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleStore.getAt(0);
						var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
						scheduleCombo.select(selectedRecord);
						scheduleCombo.fireEvent('select',scheduleCombo,selectedRecord);
					}
				}
			});
		}
	},
/*	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
		var me = this;
		var contractUnionScheduleCmb = me.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load( function(records,operation,success){
				if(success){
					if(contractUnionScheduleOccStore.getCount() == 1){
						me.lookupReference('occupationCodeCmb').select(contractUnionScheduleOccStore.getAt(0));
					}
				}
			});
		}
	},*/
	onContractUnionLocalScheduleSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.clearComboStore(false, false, true, false);
		var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load( function(records,operation,success) {
				if (success) {
					if (contractUnionScheduleOccStore.getCount() == 1) {
						var selectedRecord = contractUnionScheduleOccStore.getAt(0);
						var occupationCombo = me.lookupReference('scheduleOccupationCmb');
						occupationCombo.select(selectedRecord);
						occupationCombo.fireEvent('select',occupationCombo,selectedRecord);
					}
				}
			});
		}
	},
	loadDependentComboStore : function(selectedRecord) {
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if (selectedRecord.get('contractId') >= 0) {
		unionLocalStore.getProxy().setExtraParams({'contractId' : selectedRecord.get('contractId')});
		unionLocalStore.load(function(records,operation,success) {
			if (success) {
				if (selectedRecord.get('contractUnionId') >= 0 ) {
					var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
					contractUnionScheduleStore.getProxy().setExtraParams({'contractUnionId' : selectedRecord.get('contractUnionId')});
					contractUnionScheduleStore.load(function(records,operation,success) {
						if (success) {
							if (selectedRecord.get('contractUnionScheduleId') >= 0 ) {
								var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
								contractUnionScheduleOccStore.getProxy().setExtraParams({'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')});
								contractUnionScheduleOccStore.load( function(records,operation,success) {
									if (success) {
										// load form data
										me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
										Ext.MessageBox.hide();
									}
								});
							
							} else {
								// load form data
								me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
								Ext.MessageBox.hide();
							}
						}
					});
				} else {
					// load form data
					me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
					Ext.MessageBox.hide();
				}
			}  
		});
		} else {
			// load form data
			me.lookupReference('minCallSetUpForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.loadMincallSetupList(true);
		me.reloadGrid(me.lookupReference('minCallSetUpGrid'), me.lookupReference('minCallSetUpForm'));
		
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('minCallSetUpForm');
		me.currentGrid = me.lookupReference('minCallSetUpGrid');
		var contractCmb = me.lookupReference('mincalsetupContractNameCmb');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.contractId = contractCmb.getValue();
		formFieldValues.unionId = me.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleCode = me.lookupReference('contractUnoinScheduleCmb').getRawValue();
		formFieldValues.occupationCode = me.lookupReference('occupationCodeCmb').getSelectedRecord().get('occupationCode');
		
		if(me.currentForm.isValid()){
			if (formFieldValues.minimumCallSetupId != null && formFieldValues.minimumCallSetupId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	/*used this viewmodel initialization function to disable the save button when viewmodel is initializing*/
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this
				.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	}
});
