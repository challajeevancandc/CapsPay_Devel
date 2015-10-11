/**
 * Admin's setup - cost group details view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroupdetails-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : [ 'CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow' ],

	// For cost group combo store
	onCostGroupViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('costGroupComboList');
		// load cost group combo based on eor selection header combo
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}
	},
	
	onCostGroupSelect : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var costGroupCmb = this.lookupReference('cmbCostGroup');
		var categoryTypeByCostCodeStore = this.getStore('categoryTypeComboListByCostGroup');
		// load cost group combo based on eor selection header combo
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			categoryTypeByCostCodeStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'costGroupid' : costGroupCmb.getValue()
			});
			categoryTypeByCostCodeStore.load();
		}
	},
	
	// For category type combo store
	onCategoryTypeViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('categoryTypeComboList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},
	// For Overhead type combo store
	onOverheadTypeViewRender : function() {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = this.getStore('overheadTypeComboList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},
	//to set description and account type by cost group combo
	onCostGroupSelect : function(cmb, rec, eOpts) {
		this.lookupReference('descriptionDspField').setValue(cmb.getSelectedRecord().get('description'));
		this.lookupReference('accountTypeDspField').setValue(cmb.getSelectedRecord().get('accountType'));
	},
	onCostCodeSearchBtnClick : function(btn) {

	},
	openCostCodeSearchWin : function(btn) {
		Ext.create('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow');
	}
});
