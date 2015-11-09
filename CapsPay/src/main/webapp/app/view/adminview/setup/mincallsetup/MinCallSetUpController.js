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
		var contractNameCmb = this.lookupReference('gridContractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		var store = this.getStore('minCallSetUpList');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
			// To get min call setup list based on contractID
			store.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			store.load();
			
			this.populateWorkZone(cmb.getSelectedRecord().get('contractType'));
			//Searching the save button
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
			if (saveBtn) {
				//enabling save button
				saveBtn.setDisabled(false);
			}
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
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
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
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('minCallSetUpForm');
		this.currentGrid = this.lookupReference('minCallSetUpGrid');
		var contractCmb = this.lookupReference('gridContractNameCmb');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.contractId = contractCmb.getValue();
		formFieldValues.unionId = this.lookupReference('contractUnoinLocalCmb').getRawValue();
		formFieldValues.scheduleCode = this.lookupReference('contractUnoinScheduleCmb').getRawValue();
		formFieldValues.occupationCode = this.lookupReference('occupationCodeCmb').getSelectedRecord().get('occupationCode');
		
		if(this.currentForm.isValid()){
			if (formFieldValues.minimumCallSetupId != null && formFieldValues.minimumCallSetupId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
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
