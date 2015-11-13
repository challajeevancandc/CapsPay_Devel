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
		
	onCostCodeSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('costCodeForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord[0]);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	
	onOverHeadTypeSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('overheadTypeForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord[0]);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	
	onCostGroupSelect : function(cmb, rec, eOpts) {
		var costGroupCmb = this.lookupReference('costGroupCmb');
		//to set description and account type by cost group combo
		this.lookupReference('costGroupDescriptionDspField').setValue(costGroupCmb.getSelectedRecord().get('costGroupDescription'));
		this.lookupReference('accountTypeDspField').setValue(costGroupCmb.getSelectedRecord().get('accountType'));
		
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		
		
		var tk1Value = this.lookupReference('costGroupTk1Value');
		var categoryTypeCmb = this.lookupReference('categoryTypeCmb');
		
		var overheadCategoryTypeCmb = this.lookupReference('overheadCategoryTypeCmb');
		
		var categoryTypeByCostCodeStore = this.getStore('categoryTypeComboListByCostGroup');
		
		//for cost code
		var costCodeStore = this.getStore('costGroupCostCodeList');
		//for Overhead Type
		var overheadTypeStore = this.getStore('costGroupOverheadTypeList');
		// load cost group combo based on eor selection header combo
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			categoryTypeByCostCodeStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'costGroupId' : costGroupCmb.getValue()
			});
			categoryTypeByCostCodeStore.load();
		}
		
		if (costGroupCmb.getValue() || tk1Value.getValue() || categoryTypeCmb.getValue()) {
			costCodeStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'costGroupId' : costGroupCmb.getValue(),
				'tk1Value' : tk1Value.getValue(),
				'categoryTypeId' : categoryTypeCmb.getValue()
			});
			costCodeStore.load();
		}
		// To populate overhead type
		if (overheadCategoryTypeCmb.getValue()) {
			overheadTypeStore.getProxy().setExtraParams({
				'costGroupId' : costGroupCmb.getValue(),
				'eorId' : eorCmb.getValue(),
				'categoryTypeId' : overheadCategoryTypeCmb.getValue()
			});
			overheadTypeStore.load();
		}
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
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
	
	onSaveBtnClick : function(btn) {
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		
		var costGroupCmb = this.lookupReference('costGroupCmb');
		var accountType = this.lookupReference('accountTypeDspField');
		var categoryTypeCmb = this.lookupReference('categoryTypeCmb');
		var overheadCategoryTypeCmb = this.lookupReference('overheadCategoryTypeCmb');
		
		if (this.lookupReference('costGroupPanel').getActiveTab() == this.lookupReference('costCodeTab')) {
			this.currentForm = this.lookupReference('costCodeForm');
			this.currentGrid = this.lookupReference('costCodeGrid');
			debugger;
			var formFieldValues = this.currentForm.getValues();
			formFieldValues.eorId = eorCmb.getValue();
			formFieldValues.costGroupId = costGroupCmb.getValue();
			/*if (categoryTypeCmb.getValue() != undefined || categoryTypeCmb.getValue() != null) {
				formFieldValues.categoryTypeId = categoryTypeCmb.getValue();
			}*/
			formFieldValues.categoryType = this.lookupReference('categoryTypeField').getSelectedRecord().get('categoryType');
			formFieldValues.accountType = accountType.getValue();
			if(this.currentForm.isValid()){
				 // update the record
				if (formFieldValues.costGroupDetailId != null && formFieldValues.costGroupDetailId != '') {
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
			}
			
		} else {
			this.currentForm = this.lookupReference('overheadTypeForm');
			this.currentGrid = this.lookupReference('overheadTypeGrid');
			var formFieldValues = this.currentForm.getValues();
			formFieldValues.eorId = eorCmb.getValue();
			formFieldValues.costGroupId = costGroupCmb.getValue();
			formFieldValues.categoryTypeId = overheadCategoryTypeCmb.getValue();
			formFieldValues.overheadType = this.lookupReference('overheadTypeCmb').getSelectedRecord().get('overheadType');
			formFieldValues.overheadDescription = this.lookupReference('overheadTypeCmb').getSelectedRecord().get('description');
			if(this.currentForm.isValid() && this.overHeadTypeValid()){
				 // update the record
				if (formFieldValues.costGroupOverheadTypeId != null && formFieldValues.costGroupOverheadTypeId != '') {
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
			}
		}
	},	
	overHeadTypeValid : function() {
		var overheadCategoryTypeCmb = this.lookupReference('overheadCategoryTypeCmb');
		if (overheadCategoryTypeCmb.getValue() == null || overheadCategoryTypeCmb.getValue() == undefined) {
			Helper.showMessage('Error','You must select overhead Type before saving',null,Ext.MessageBox.ERROR);
			overheadCategoryTypeCmb.focus();
			return false;
		}
		return true;
	},
	// Deleting the form
	onDeleteBtnClick : function(btn) {
		if (this.lookupReference('costGroupPanel').getActiveTab() == this.lookupReference('costCodeTab')) {
			this.currentForm = this.lookupReference('costCodeForm');
			this.currentGrid = this.lookupReference('costCodeGrid');
			var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
			selectedRecord.updateDatetime = null;
			this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
		} else {
			this.currentForm = this.lookupReference('overheadTypeForm');
			this.currentGrid = this.lookupReference('overheadTypeGrid');
			var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
			selectedRecord.updateDatetime = null;
			this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
		}
	},
	
	onClearBtnClick : function(btn) {
		if (this.lookupReference('costGroupPanel').getActiveTab() == this.lookupReference('costCodeTab')) {
			this.resetFormFields(this.lookupReference('costCodeForm'));
		} else {
			this.resetFormFields(this.lookupReference('overheadTypeForm'));
		}
	},
	
	onRefreshBtnClick : function(btn) {
		if (this.lookupReference('costGroupPanel').getActiveTab() == this.lookupReference('costCodeTab')) {
			this.reloadGrid(this.lookupReference('costCodeGrid'), this.lookupReference('costCodeForm'));
		} else {
			this.reloadGrid(this.lookupReference('overheadTypeGrid'), this.lookupReference('overheadTypeForm'));
		}
		
	},
	
	openCostCodeSearchWin : function(btn) {
		var me = this ;
		var costCodeSearchWindow = Ext.create('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow');
		var costCodeSearchViewController = costCodeSearchWindow.getController();
		if(this.lookupReference('txtTk1Value')){
			if(this.lookupReference('txtTk1Value').getValue().trim() != '') {
				costCodeSearchViewController.lookupReference('txtTk1Value').setValue(this.lookupReference('txtTk1Value').getValue());
				var costCodeSearchStore = costCodeSearchViewController.getStore('costCodeSearchList');
				costCodeSearchStore.getProxy().setExtraParams({
					'tk1Value' : me.lookupReference('txtTk1Value').getValue().trim()
				});
				costCodeSearchStore.load();
			}
		}
		// pass parent controller to pop up window
		costCodeSearchViewController.parentViewController = me;
	}
});
