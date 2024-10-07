/**
 * view controller of system's NonSymTax view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxController', {
	extend : 'Ext.app.ViewController',
	/* me mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-nonsymmetrytax-viewctrl',
	requires : ['CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow'],

	onFindTaxTypeReplaceBtnClick : function(btn) {
		this.onFindTaxTypeClick(2);
	},
	onFindTaxTypeBtnClick : function(btn) {
		this.onFindTaxTypeClick(1);
	},
	onFindTaxTypeClick : function(txtcurrentTaxType) {
		// open tax type search window
		var me = this;
		var taxTypeSearchWindow = Ext.create('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow');
		var taxTypeSearchViewController = taxTypeSearchWindow.getController();
		taxTypeSearchViewController.lookupReference('txtcurrentTaxType').setValue(txtcurrentTaxType);
		var taxtype = null;
		if (txtcurrentTaxType == 1) {
			if (me.lookupReference('taxTypeCombo').getRawValue() != '') {
				taxtype = me.lookupReference('taxTypeCombo').getRawValue();
			}
		} else if (txtcurrentTaxType == 2) {
			if (me.lookupReference('taxTypeReplaceCombo').getRawValue() != '') {
				taxtype = me.lookupReference('taxTypeReplaceCombo').getRawValue();
			}
		}
		if (taxtype != null) {
			taxTypeSearchViewController.lookupReference('txtTaxTypeSearch').setValue(taxtype);
			var taxTypeSearchStore = taxTypeSearchViewController.getStore('taxTypeSearchList');
			taxTypeSearchStore.getProxy().setExtraParams({
				'paramValue' : taxtype,
				'paramType' : taxTypeSearchViewController.lookupReference('taxTypeSearchableFieldCmb').getValue(),
				'isFederal' : taxTypeSearchViewController.lookupReference('isFederalCmb').getValue() ? 1 : 0,
				'isEmployer' : taxTypeSearchViewController.lookupReference('isEmployerCmb').getValue() ? 1 : 0,
				'state' : taxTypeSearchViewController.lookupReference('stateTaxFieldCmb').getValue(),
				'isState' : taxTypeSearchViewController.lookupReference('isStateCmb').getValue() ? 1 : 0,
				'isLocal' : taxTypeSearchViewController.lookupReference('isLocalCmb').getValue() ? 1 : 0,
				'excludeBilling' : taxTypeSearchViewController.lookupReference('excludeBillingCmb').getValue() ? 1 : 0,
				'excludeEor' : taxTypeSearchViewController.lookupReference('excludeEorCmb').getValue() ? 1 : 0
			});
			taxTypeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (taxTypeSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'This Tax Type cannot be found. Please enter a valid Tax Type.', null, Ext.MessageBox.ERROR);
					}
				}
			});
		}
		// pass parent controller to pop up window
		taxTypeSearchViewController.parentViewController = me;
	},
	afterViewRender : function() {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso', countryCombo.getValue());
	},

	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('cmbState').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso', countryCombo.getValue());
		}
	},
	onEorSelect : function(cmb, rec, eOpts) {
		var me = this;
		var eorId = me.lookupReference('eorCmb');
		me.lookupReference('clientItemSelectorField').getStore().removeAll();
		me.lookupReference('clientItemSelectorField').clearValue();
		var clientStore = me.lookupReference('clientItemSelectorField');
		if (eorId.getValue() != null) {
			clientStore.getStore().getProxy().setExtraParams({
				'eorId' : eorId.getValue()
			});
			clientStore.getStore().load();
		}
	},
	isAllEmployeeTypesExceptCorporationChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('employeeTypeCmb').setDisabled(false);
			me.lookupReference('employeeTypeCmb').setValue("");
		} else {
			me.lookupReference('employeeTypeCmb').setDisabled(true);
			me.lookupReference('employeeTypeCmb').setValue("");
		}
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			var me = this;
			me.lookupReference('citizenStatusCmb').setValue("");
			// store nonSymmetryTaxId
			me.nonSymmetryTaxId = selectedRecord.get('nonSymmetryTaxId');
			if (!Ext.isEmpty(selectedRecord.data.employeeTypeIdList)) {
				selectedRecord.data.employeeTypeId = selectedRecord.data.employeeTypeIdList.split(",");
			}
			if (!Ext.isEmpty(selectedRecord.data.citizenStatusList)) {
				selectedRecord.data.citizenId = selectedRecord.data.citizenStatusList.split(",");
			}
			// Getting the current form object
			me.currentForm = this.lookupReference('nonSymmetryTaxForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(this.currentForm);

			me.lookupReference('clientItemSelectorField').getStore().removeAll();
			me.lookupReference('clientItemSelectorField').clearValue();
			var eorId = me.lookupReference('eorCmb');
			// if (eorId.getValue()) {
			var clientStore = me.lookupReference('clientItemSelectorField');
			clientStore.getStore().getProxy().setExtraParams({
				'eorId' : eorId.getValue()
			});
			clientStore.getStore().load(function(records, operation, success) {
				if (success) {
					// Load effective dated rows combo store
					var nonSymmetryTaxClientListStore = me.getStore('systemNonSymmetryTaxClientList');
					nonSymmetryTaxClientListStore.getProxy().setExtraParams({
						nonSymmetryTaxId : selectedRecord.get('nonSymmetryTaxId')
					});
					nonSymmetryTaxClientListStore.load(function(records, operation, success) {
						if (success) {
							Ext.MessageBox.hide();
							if (records.length > 0) {
								if (nonSymmetryTaxClientListStore) {
									var json = [];
									var deactivatedSets = "";
									for (var i = 0; i < nonSymmetryTaxClientListStore.getCount(); i++ ) {
										if (nonSymmetryTaxClientListStore.getAt(i).data.clientId) {
											if (deactivatedSets.length > 0)
												deactivatedSets += '","';
											deactivatedSets += nonSymmetryTaxClientListStore.getAt(i).data.clientId;
											json[i] = nonSymmetryTaxClientListStore.getAt(i).data.clientId;
										}
									}
									var itemSelectorField = me.lookupReference('clientItemSelectorField');
									itemSelectorField.setValue(json);
								}
							}
						}
					});
				}
			});
		}
	},
	onTaxTypeSelect : function() {
		var me = this;
	},
	onTaxTypeReplaceSelect : function() {
		var me = this;
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('nonSymmetryTaxForm');
		me.currentGrid = me.lookupReference('nonSymmetryTaxGrid');
		var nonSymmetryTax = me.lookupReference('nonSymmetryTax').getValues();

		if (me.lookupReference('taxTypeCombo').getSelectedRecord()) {
			nonSymmetryTax.taxType = me.lookupReference('taxTypeCombo').getSelectedRecord().get('taxType');
			nonSymmetryTax.taxTypeDescription = me.lookupReference('taxTypeCombo').getSelectedRecord().get('description');
		}
		nonSymmetryTax.corpCode = me.lookupReference('eorCmb').getRawValue();
		if (me.lookupReference('employeeTypeCmb').getSelectedRecord()) {
			nonSymmetryTax.employeeType = me.lookupReference('employeeTypeCmb').getSelectedRecord().get('employeeType');
		}
		if (me.lookupReference('citizenStatusCmb').getSelectedRecord()) {
			nonSymmetryTax.citizenStatus = me.lookupReference('citizenStatusCmb').getSelectedRecord().get('citizenId');
		}
		nonSymmetryTax.isTaxRelief = me.lookupReference('taxReliefCb').getValue() ? 1 : 0;
		nonSymmetryTax.taxReliefRate = me.lookupReference('taxReliefRateField').getValue();
		nonSymmetryTax.taxReliefEffectiveDate =  me.lookupReference('taxReliefEffectiveDateField').getValue();
		delete nonSymmetryTax.employeeTypeId;
		//For Employee Type Multiselection List
		var nonSymmetryTaxEmployeeTypeDtoList = [];
		var employeeTypeSelectorFieldList = me.lookupReference('employeeTypeCmb').getValue();
		if (employeeTypeSelectorFieldList.length != 0) {
			for (var i = 0; i < employeeTypeSelectorFieldList.length; i++ ) {
				nonSymmetryTaxEmployeeTypeForm = me.lookupReference('nonSymmetryTaxEmployeeTypeForm').getValues();
				nonSymmetryTaxEmployeeTypeForm.nonSymmetryTaxId = me.lookupReference('txtNonSymmetryTaxId').getValue();
				nonSymmetryTaxEmployeeTypeForm.employeeTypeId = employeeTypeSelectorFieldList[i];
				nonSymmetryTaxEmployeeTypeDtoList.push(nonSymmetryTaxEmployeeTypeForm);
			}
			nonSymmetryTax.nonSymmetryTaxEmployeeTypeDtoList = nonSymmetryTaxEmployeeTypeDtoList;
		}
		
		//For Client List Selection
		var nonSymmetryTaxClientDtoList = [];
		var itemSelectorFieldList = me.lookupReference('clientItemSelectorField').getValue();
		if (itemSelectorFieldList.length != 0) {
			for (var i = 0; i < itemSelectorFieldList.length; i++ ) {
				nonSymmetryTaxClientForm = me.lookupReference('nonSymmetryTaxClientForm').getValues();
				nonSymmetryTaxClientForm.nonSymmetryTaxId = me.lookupReference('txtNonSymmetryTaxId').getValue();
				nonSymmetryTaxClientForm.clientId = itemSelectorFieldList[i];
				nonSymmetryTaxClientDtoList.push(nonSymmetryTaxClientForm);
			}
			nonSymmetryTax.nonSymmetryTaxClientDtoList = nonSymmetryTaxClientDtoList;
		}
		var nonSymmetryTaxCitizenStatusDtoList = [];
		var citizenStatusSelectorFieldList = me.lookupReference('citizenStatusCmb').getValue();
		if (citizenStatusSelectorFieldList.length != 0) {
			for (var i = 0; i < citizenStatusSelectorFieldList.length; i++ ) {
				nonSymmetryTaxCitizenStatusForm = me.lookupReference('nonSymmetryTaxCitizenStatusForm').getValues();
				nonSymmetryTaxCitizenStatusForm.nonSymmetryTaxId = me.lookupReference('txtNonSymmetryTaxId').getValue();
				nonSymmetryTaxCitizenStatusForm.nonSymmetryTaxCitizenStatus = citizenStatusSelectorFieldList[i];
				nonSymmetryTaxCitizenStatusDtoList.push(nonSymmetryTaxCitizenStatusForm);
			}
			nonSymmetryTax.nonSymmetryTaxCitizenStatusDtoList = nonSymmetryTaxCitizenStatusDtoList;
		}
		var formFieldValues = nonSymmetryTax;
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (formFieldValues.nonSymmetryTaxId != null && formFieldValues.nonSymmetryTaxId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}

	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								Ext.MessageBox.hide();
								me.reloadGrid(currentGrid, currentForm);
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	
	// Deleting the form
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('nonSymmetryTaxForm');
		me.currentGrid = me.lookupReference('nonSymmetryTaxGrid');
		var nonSymmetryTax = me.lookupReference('nonSymmetryTax').getValues();
		nonSymmetryTax.updateDatetime = null;
		delete nonSymmetryTax.employeeTypeId;
		me.deleteFormDetails(me.currentGrid, me.currentForm, nonSymmetryTax);
	},

	onClearBtnClick : function() {
		var me = this;
		me.lookupReference('clientItemSelectorField').getStore().removeAll();
		me.lookupReference('nonSymmetryTaxForm').reset();
	},

	isValidContent : function() {
		var me = this;
		var taxTypeCombo = me.lookupReference('taxTypeCombo').getValue();
		var taxTypeReplaceCombo = me.lookupReference('taxTypeReplaceCombo').getValue();
		var taxRateField = me.lookupReference('taxRateField').getValue();
		var effectiveDateField = me.lookupReference('effectiveDateField').getValue();

		if (taxTypeCombo == null || taxTypeCombo == "") {
			Ext.Msg.alert('Non Symmetry Tax Error', 'A valid Tax Type must be selected.');
			me.lookupReference('taxTypeCombo').focus();
			return false;
		} else if ((taxRateField == null || taxRateField == 0) && (taxTypeReplaceCombo == null || taxTypeReplaceCombo == "")) {
			Ext.Msg.alert('Non Symmetry Tax Error', 'Tax Rate can not be 0 or blank if Tax Type To Replace is not selected.');
			me.lookupReference('taxRateField').focus();
			return false;
		} else if (effectiveDateField == null || effectiveDateField == "") {
			Ext.Msg.alert('Non Symmetry Tax Error', 'Effective Date can not be blank.');
			me.lookupReference('effectiveDateField').focus();
			return false;
		}
		return true;
	},
	
	onActiveChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var currentDate = new Date();
		if (newValue) {
			me.lookupReference('taxReliefCb').setDisabled(false);
		} else {
			me.lookupReference('taxReliefCb').setDisabled(true);
			me.lookupReference('taxReliefCb').reset();
		}
	},
	
	onTaxReliefChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var currentDate = new Date();
		if (newValue) {
			me.lookupReference('taxReliefRateField').setDisabled(false);
			me.lookupReference('taxReliefRateField').setValue(100);
			me.lookupReference('taxReliefEffectiveDateField').setDisabled(false);
			if (Ext.isEmpty(me.lookupReference('taxReliefEffectiveDateField').getValue())) {
				me.lookupReference('taxReliefEffectiveDateField').setValue(new Date());
			}
		} else {
			me.lookupReference('taxReliefRateField').setDisabled(true);
			me.lookupReference('taxReliefRateField').reset();
			me.lookupReference('taxReliefEffectiveDateField').setDisabled(true);
		}
	}
});
