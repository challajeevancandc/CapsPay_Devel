/**
 * Admin's setup - cost group details view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-costgroupdetails-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow', 'CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindow',  'CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindow'],
	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord != undefined) {
			if (trackingKeyRecord.tk1Allow == 1) {
				me.lookupReference('costGroupTk1Value').setFieldLabel(trackingKeyRecord.tk1Name);
				if (me.lookupReference('costCodeTab')) {
					me.lookupReference('costCodeTk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					me.lookupReference('costCodeTk1Column').setText(trackingKeyRecord.tk1Name);
					me.lookupReference('costCodeTk1Name').show();
					me.lookupReference('costCodeTk1Column').show();
				}
				if (me.lookupReference('overheadTypeTab')) {
					me.lookupReference('overheadTypeTk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					me.lookupReference('overheadTypeTk1Column').setText(trackingKeyRecord.tk1Name);
					me.lookupReference('overheadTypeTk1Name').show();
					me.lookupReference('overheadTypeTk1Column').show();
				}
			}
		}
	},
	// For cost group combo store
	onCostGroupViewRender : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = me.getStore('costGroupComboList');
		// load cost group combo based on eor selection header combo
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}
		// set tracking keys
		me.setTrackingKeys();

	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference(me.lookupReference('costGroupPanel').getActiveTab().formReference);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(this.currentForm);
		}
	},

	clearComboStore : function() {
		var me = this;
		me.lookupReference('costGroupTk1Value').setValue('');
		me.getStore('categoryTypeComboListByCostGroup').removeAll();
		me.lookupReference('categoryTypeCmb').clearValue();
		me.lookupReference('overheadCategoryTypeCmb').clearValue();
		me.getStore('costGroupCostCodeList').removeAll();
		// for Overhead Type
		me.getStore('costGroupOverheadTypeList').removeAll();
	},

	onCostGroupSelect : function(cmb, rec, eOpts) {
		var me = this;
		me.lookupReference('costCodeForm').reset();
		me.clearComboStore();
		var costGroupCmb = me.lookupReference('costGroupCmb');
		// to set description and account type by cost group combo
		if (costGroupCmb.getSelectedRecord()) {
			me.lookupReference('costGroupDescriptionDspField').setValue(costGroupCmb.getSelectedRecord().get('costGroupDescription'));
			me.lookupReference('accountTypeDspField').setValue(costGroupCmb.getSelectedRecord().get('accountType'));
		}
		me.loadCostCode();
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', cmb.up('tabpanel').getActiveTab())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
	},

	onTk1EnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadCostCode(button, e, options);
		}
	},

	onGridCategorySelect : function(cmb, rec, eOpts) {
		var me = this;
		me.loadCostCode();
	},

	onOverheadCategorySelect : function(cmb, rec, eOpts) {
		var me = this;
		me.lookupReference('overheadTypeForm').reset();
		me.loadCostCode();
	},

	loadCostCode : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];

		var costGroupCmb = me.lookupReference('costGroupCmb');
		var tk1Value = me.lookupReference('costGroupTk1Value');
		var categoryTypeCmb = me.lookupReference('categoryTypeCmb');

		var overheadCategoryTypeCmb = me.lookupReference('overheadCategoryTypeCmb');

		var categoryTypeByCostCodeStore = me.getStore('categoryTypeComboListByCostGroup');

		// for cost code
		var costCodeStore = me.getStore('costGroupCostCodeList');
		// for Overhead Type
		var overheadTypeStore = me.getStore('costGroupOverheadTypeList');
		if (costGroupCmb.getValue()) {
			// load category combo based on eor selection header combo
			if (eorCmb.getValue()) {
				// To populate Union Local Combo based on contractID
				categoryTypeByCostCodeStore.getProxy().setExtraParams({
					'eorId' : eorCmb.getValue(),
					'costGroupId' : costGroupCmb.getValue()
				});
				categoryTypeByCostCodeStore.load();
			}

			// To populate cost code list
			if (costGroupCmb.getValue() || tk1Value.getValue() || categoryTypeCmb.getValue()) {
				costCodeStore.getProxy().setExtraParams({
					'eorId' : eorCmb.getValue(),
					'costGroupId' : costGroupCmb.getValue(),
					'tk1Value' : tk1Value.getValue(),
					'categoryTypeId' : categoryTypeCmb.getValue()
				});
				costCodeStore.load();
			}
			// To populate overhead type list
			if (overheadCategoryTypeCmb.getValue()) {
				overheadTypeStore.getProxy().setExtraParams({
					'costGroupId' : costGroupCmb.getValue(),
					'eorId' : eorCmb.getValue(),
					'categoryTypeId' : overheadCategoryTypeCmb.getValue()
				});
				overheadTypeStore.load();
			}
		} else {
			Helper.showMessage('Error', 'You must select Cost Group.', null, Ext.MessageBox.ERROR);
		}

	},

	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},

	// For category type combo store
	onCategoryTypeViewRender : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = me.getStore('categoryTypeComboList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},

	// For Overhead type combo store
	onOverheadTypeViewRender : function() {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var store = me.getStore('overheadTypeComboList');
		// load cost group combo based on eor selection header combo
		Helper.getStoreRecordsBasedUponId(store, eorCmb);
	},

	onSaveValidateForm : function(btn) {
		var me = this;
		// get the current form
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			me.currentForm = me.lookupReference('costCodeForm');
		} else {
			me.currentForm = me.lookupReference('overheadTypeForm');
		}

		if (me.currentForm.isValid()) {
			return me.onSaveBtnClick(btn);
		} else {
			Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed!", null, Ext.MessageBox.ALERT);
			return;
		}
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var costGroupCmb = me.lookupReference('costGroupCmb');
		var accountType = me.lookupReference('accountTypeDspField');
		var overheadCategoryTypeCmb = me.lookupReference('overheadCategoryTypeCmb');

		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			me.currentForm = me.lookupReference('costCodeForm');
			me.currentGrid = me.lookupReference('costCodeGrid');
			var formFieldValues = me.currentForm.getValues();
			formFieldValues.eorId = eorCmb.getValue();
			formFieldValues.costGroupId = costGroupCmb.getValue();
			/*
			 * if (categoryTypeCmb.getValue() != undefined || categoryTypeCmb.getValue() != null) { formFieldValues.categoryTypeId = categoryTypeCmb.getValue(); }
			 */
			if (me.lookupReference('categoryTypeField').getSelectedRecord()) {
				formFieldValues.categoryType = me.lookupReference('categoryTypeField').getSelectedRecord().get('categoryType');
			}
			formFieldValues.accountType = accountType.getValue();
			if (me.currentForm.isValid()) {
				// update the record
				if (formFieldValues.costGroupDetailId != null && formFieldValues.costGroupDetailId != '') {
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				} else { // new record saving
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
				}
			}

		} else {
			me.currentForm = me.lookupReference('overheadTypeForm');
			me.currentGrid = me.lookupReference('overheadTypeGrid');
			var formFieldValues = me.currentForm.getValues();
			formFieldValues.eorId = eorCmb.getValue();
			formFieldValues.costGroupId = costGroupCmb.getValue();
			formFieldValues.categoryTypeId = overheadCategoryTypeCmb.getValue();
			formFieldValues.overheadType = me.lookupReference('overheadTypeCmb').getSelectedRecord().get('overheadType');
			formFieldValues.overheadDescription = me.lookupReference('overheadTypeCmb').getSelectedRecord().get('description');
			if (me.currentForm.isValid() && me.overHeadTypeValid()) {
				// update the record
				if (formFieldValues.costGroupOverheadTypeId != null && formFieldValues.costGroupOverheadTypeId != '') {
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				} else { // new record saving
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
				}
			}
		}
	},

	overHeadTypeValid : function() {
		var me = this;
		var overheadCategoryTypeCmb = me.lookupReference('overheadCategoryTypeCmb');
		if (overheadCategoryTypeCmb.getValue() == null || overheadCategoryTypeCmb.getValue() == undefined) {
			Helper.showMessage('Error', 'You must select overhead Type before saving', null, Ext.MessageBox.ERROR);
			overheadCategoryTypeCmb.focus();
			return false;
		}
		return true;
	},

	// Deleting the form
	onDeleteBtnClick : function(btn) {
		var me = this;
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			me.currentForm = me.lookupReference('costCodeForm');
			me.currentGrid = me.lookupReference('costCodeGrid');
			var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
			formFieldValues.updateDatetime = null;
			//me.deleteFormDetailss(me.currentGrid, me.currentForm, formFieldValues);
			var deleteList = [];
			for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.costGroupDetailId=formFieldValues[i].get('costGroupDetailId');
			dltList.deleted=1;
			deleteList.push(dltList);
		}
			try {Ext.Msg.show({
								title : 'Delete Record',
								message : 'Are you sure want to delete selected Records?',
								buttons : Ext.Msg.YESNO,
								fn : function(btn) {
									if (btn === 'yes') {
										Helper.showProgressWin('Deleting Records...', 'Please wait...');
											me.deleteCostCodes(deleteList);
									}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	
		} else {
			me.currentForm = me.lookupReference('overheadTypeForm');
			me.currentGrid = me.lookupReference('overheadTypeGrid');
			var formFieldValues = me.currentGrid.getSelectionModel().getSelection();
			formFieldValues.updateDatetime = null;
			//me.deleteFormDetailss(me.currentGrid, me.currentForm, formFieldValues);
			var deleteList = [];
		for (var i = 0; i < formFieldValues.length; i++ ) {
			var dltList = {};
			dltList.costGroupOverheadTypeId=formFieldValues[i].get('costGroupOverheadTypeId');
			dltList.deleted=1;
			deleteList.push(dltList);
		}
			try {Ext.Msg.show({
								title : 'Delete Record',
								message : 'Are you sure want to delete selected Records?',
								buttons : Ext.Msg.YESNO,
								fn : function(btn) {
									if (btn === 'yes') {
										Helper.showProgressWin('Deleting Records...', 'Please wait...');
											me.deleteOverheadType(deleteList);
									}
								}
							});
				} catch (ex) {
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
	
		}
	},
	deleteCostCodes :  function(formFieldValues) {
					var me = this;
					me.currentForm = me.lookupReference('costCodeForm');
					me.currentGrid = me.lookupReference('costCodeGrid');
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'costGroupDetailController/deleteCostGroupDetails',//service
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				Ext.Msg.alert('Success', response.responseText);
				me.onRefreshBtnClick();
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	deleteOverheadType :  function(formFieldValues) {
					var me = this;
					me.currentForm = me.lookupReference('overheadTypeForm');
					me.currentGrid = me.lookupReference('overheadTypeGrid');
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'costGroupDetailController/deleteCostGroupOverheadType',//service
			timeout : 600000, // 120 seconds
			method : 'POST',
			jsonData : formFieldValues,
			success : function(response) {
				Ext.Msg.alert('Success', response.responseText);
				me.onRefreshBtnClick();
			},
			failure : function(response) {
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	

	onClearBtnClick : function(btn) {
		var me = this;
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			me.resetFormFields(me.lookupReference('costCodeForm'));
		} else {
			me.resetFormFields(me.lookupReference('overheadTypeForm'));
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			me.reloadGrid(me.lookupReference('costCodeGrid'), me.lookupReference('costCodeForm'));
		} else {
			me.reloadGrid(me.lookupReference('overheadTypeGrid'), me.lookupReference('overheadTypeForm'));
		}
		var categoryTypeByCostCodeStore = me.getStore('categoryTypeComboListByCostGroup');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var costGroupCmb = me.lookupReference('costGroupCmb');
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			categoryTypeByCostCodeStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'costGroupId' : costGroupCmb.getValue()
			});
			categoryTypeByCostCodeStore.load();
		}
	},

	onTk1ValueEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			if (me.lookupReference('costCodeTk1Name').getValue() != "") {
				me.openCostCodeSearchWin(button, e, options);
			} else {
				Helper.showMessage('Error', 'To search for a cost code, you must enter a partial cost code.', null, Ext.MessageBox.ERROR);
			}
		}
	},

	openCostCodeSearchWin : function(btn) {
		var me = this;
		var costCodeSearchWindow = Ext.create('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindow');
		var costCodeSearchViewController = costCodeSearchWindow.getController();
		if (me.lookupReference('costCodeTk1Name').getValue()) {
			if (me.lookupReference('costCodeTk1Name').getValue().trim() != '') {
				costCodeSearchViewController.lookupReference('tk1Name').setValue(me.lookupReference('costCodeTk1Name').getValue());
				var costCodeSearchStore = costCodeSearchViewController.getStore('costCodeSearchList');
				costCodeSearchStore.getProxy().setExtraParams({
					'tk1Value' : me.lookupReference('costCodeTk1Name').getValue().trim()
				});
				costCodeSearchStore.load();
			}
		}
		// pass parent controller to pop up window
		costCodeSearchViewController.parentViewController = me;
	},

	onClearFilterBtnClick : function(btn) {
		// Get current grid Object
		var me = this;
		var currentGrid = null;
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			currentGrid = this.lookupReference('costCodeGrid');
		} else {
			currentGrid = this.lookupReference('overheadTypeGrid');
		}
		var len = currentGrid.getVisibleColumns().length;
		var columns = currentGrid.getVisibleColumns();
		// To remove the text from filter
		for (var i = 0; i < len; i++ ) {
			var filter = columns[i].filter;
			// if (columns[i].xtype != 'rownumberer' && filter.inputItem != undefined) {
			if (columns[i].xtype != 'rownumberer') {

				if (filter.type == 'int' || filter.type == 'number' || filter.type == 'float') {
					// filter.setValue(null);
					if (filter.filter.eq.getValue() || filter.filter.gt.getValue() || filter.filter.lt.getValue()) {
						filter.setValue({
							eq : null,
							lt : null,
							gt : null
						});
					}
				} else if (filter.type == 'date') {
					if (filter.filter.eq.getValue() || filter.filter.gt.getValue() || filter.filter.lt.getValue()) {
						filter.setValue({
							eq : null,
							lt : null,
							gt : null
						});
					}
				} else if (filter.type == 'boolean' && filter.dataIndex == 'IsActive' && filter.defaultValue) {
					filter.filter.setValue(true);
				} else {
					filter.filter.setValue("");
				}

			}
		}
		// To remove the all filters
		currentGrid.clearFilters(true);
	},
	onImportBtnClick : function(btn) {
		// import code will go here
		var me = this;
		var costGroupCmb = me.lookupReference('costGroupCmb');
		var accountTypeDspField = me.lookupReference('accountTypeDspField');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			if (costGroupCmb.getValue() != null && costGroupCmb.getValue() != "") {
				var importWindow = Ext.create('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindow');
				var importWindowViewController = importWindow.getController();
				importWindowViewController.lookupReference('costGroupDetailsImportGrid').getStore().removeAll();
				importWindowViewController.lookupReference('costCodeDetailRef').setValue(costGroupCmb.getValue());
				importWindowViewController.lookupReference('costCodeDetailRawValueRef').setValue(costGroupCmb.getRawValue());
				importWindowViewController.lookupReference('accountTypeDspFieldRef').setValue(accountTypeDspField.getValue());
				importWindowViewController.lookupReference('eorCmbRef').setValue(eorCmb.getValue());
				importWindowViewController.parentViewController = me;
			} else {
				Helper.showMessage('Error', 'You must select Cost group before importing.', null, Ext.MessageBox.ERROR);
			}
		} else {
			if (costGroupCmb.getValue() != null && costGroupCmb.getValue() != "") {
				var categoryType = me.lookupReference('overheadCategoryTypeCmb').getValue();
				var categoryTypeName = me.lookupReference('overheadCategoryTypeCmb').getRawValue();
				if(categoryType == null || categoryType == ""){
					Helper.showMessage('Error', 'You must select Category type before importing.', null, Ext.MessageBox.ERROR);
					return;
				}
				var importWindow = Ext.create('CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindow');
				var importWindowViewController = importWindow.getController();
				importWindowViewController.lookupReference('overHeadTypeImportGrid').getStore().removeAll();
				importWindowViewController.lookupReference('costCodeDetailRef').setValue(costGroupCmb.getValue());
				importWindowViewController.lookupReference('costCodeDetailRawValueRef').setValue(costGroupCmb.getRawValue());
				importWindowViewController.lookupReference('accountTypeDspFieldRef').setValue(accountTypeDspField.getValue());
				importWindowViewController.lookupReference('eorCmbRef').setValue(eorCmb.getValue());
				importWindowViewController.lookupReference('overheadCategoryTypeCmb').setValue(categoryType);
				importWindowViewController.lookupReference('overheadCategoryTypeNameCmb').setValue(categoryTypeName);
				importWindowViewController.parentViewController = me;
			} else {
				Helper.showMessage('Error', 'You must select Cost group before importing.', null, Ext.MessageBox.ERROR);
			}
		}
		
	},
	
	onExportBtnClick : function(btn) {
		var me = this;
		
		var costGroupCmb = me.lookupReference('costGroupCmb');
		var tk1Value = me.lookupReference('costGroupTk1Value');
		var categoryTypeCmb = me.lookupReference('categoryTypeCmb');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (me.lookupReference('costGroupPanel').getActiveTab() == me.lookupReference('costCodeTab')) {
			if (costGroupCmb != null && costGroupCmb.getValue() != null && costGroupCmb.getValue() != "") {
				var paramsObject = {
						costGroupId : costGroupCmb.getValue(),
						tk1Value : tk1Value.getValue(),
						category : categoryTypeCmb.getValue()== null?"":categoryTypeCmb.getValue(),
						eorId : eorCmb.getValue(),
						tk1Name : me.lookupReference('costCodeTk1Column').text						
				};
				me.sendAjaxRequestforCostCodeDetails('costGroupDetailController/exportCostCodeDetails', paramsObject);
			} else {
				Helper.showMessage('Error', 'You must select Cost Group before exporting.', null, Ext.MessageBox.ERROR);
			}
		} else {
			if (costGroupCmb != null && costGroupCmb.getValue() != null && costGroupCmb.getValue() != "") {
				var categoryType = me.lookupReference('overheadCategoryTypeCmb').getValue();
				if(categoryType == null || categoryType == ""){
					Helper.showMessage('Error', 'You must select Category type before exporting.', null, Ext.MessageBox.ERROR);
					return;
				}
				var paramsObject = {
						costGroupId : costGroupCmb.getValue(),
						tk1Value : tk1Value.getValue(),
						category : categoryType,
						eorId : eorCmb.getValue(),
						tk1Name : me.lookupReference('overheadTypeTk1Column').text
				};
				me.sendAjaxRequestforCostCodeDetails('costGroupDetailController/exportOverheadDetails', paramsObject);
			} else {
				Helper.showMessage('Error', 'You must select Cost Group before exporting.', null, Ext.MessageBox.ERROR);
			}
		}
		
	},
	
	sendAjaxRequestforCostCodeDetails  : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?costGroupId=" + paramsObject.costGroupId + "&tk1Value=" + paramsObject.tk1Value + "&category=" + paramsObject.category + "&eorId=" + paramsObject.eorId + "&tk1Name=" +paramsObject.tk1Name);
		return;
	}
	
});
