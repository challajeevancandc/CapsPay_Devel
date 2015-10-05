/**
 * Admin's setup - Contract Union Schedule Occupation detail viewcontroller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : [ 'CapsPay.view.adminview.setup.contractunionscheduleoccupations.CostCodeSearchWindow' ],
	alias : 'controller.setup-contractunionscheduleoccupation-viewctrl',

	onContractSelect : function(cmb, rec, eOpts) {
		var contractNameCmb = this.lookupReference('gridContractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load();
		}
	},
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var contractUnionCmb = this.lookupReference('gridContractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load();
		}
	},

	onContractUnionLocalScheduleSelect : function(cmb, rec,	eOpts) {
		var store = this.getStore('setupContractUnionScheduleOccupationList');
		// populate union locals combo based upon contract id
		Helper.getStoreRecordsBasedUponId(store, cmb);
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	// used this viewmodel initialization function to disable
	// the save
	// button when
	// viewmodel is
	// initializing
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query(
				'button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	openCostCodeSearchWin : function(btn) {
		// open cost code search window
		Ext.create('CapsPay.view.adminview.setup.contractunionscheduleoccupations.CostCodeSearchWindow');
	}
});
