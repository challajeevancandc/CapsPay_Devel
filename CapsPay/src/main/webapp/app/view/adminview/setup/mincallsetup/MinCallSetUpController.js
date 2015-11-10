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
		var contractNameCmb = me.lookupReference('gridContractNameCmb');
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
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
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
	},
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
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
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.onContractSelect(me.lookupReference('gridContractNameCmb'));
		me.lookupReference('minCallSetUpForm').reset();
		//me.reloadGrid(me.lookupReference('clientExpenseCostCodeGrid'),	me.lookupReference('clientExpenseCostCodeForm'));
		
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('minCallSetUpForm');
		me.currentGrid = me.lookupReference('minCallSetUpGrid');
		var contractCmb = me.lookupReference('gridContractNameCmb');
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
