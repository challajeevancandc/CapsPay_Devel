/**
 * Admin's rules - Fringe Rule Lines view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringerulelines-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow', 'CapsPay.model.rules.FringeRuleLineDetail','CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow'],

	formFieldValues : '',
	fringeLineId : null,
	currentEffectiveDate : null,
	fringeLineDetailWelfareDaysList : [],
	welfareDaysHeaderData : {},

	onFringeRuleSelect : function(cmb, rec, eOpts) {
		// reset the view fields
		var me = this;
		me.resetFormFields(me.lookupReference('fringeRuleLinesForm'));
		var fringeRuleId = me.lookupReference('gridFringeRuleCmb');
		var fringeLineStore = me.getStore('fringeRuleLinesList');
		if (fringeRuleId.getValue()) {
			// To populate Union Local Combo based on contractID
			fringeLineStore.getProxy().setExtraParams({
				'fringeRuleId' : fringeRuleId.getValue()
			});
			fringeLineStore.load();
		}
		me.enableDisableButtons(false);
	},

	onEffectiveDateSelect : function(combo, record, eOpts) {
		var me = this;
		// Helper.showProgressWin('Loading...','Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchFringeRuleLineDetail(me.fringeLineId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate');// Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			// store fringeLineId
			me.fringeLineId = selectedRecord.get('fringeLineId');
			// Getting the current form object
			me.currentForm = me.lookupReference('fringeRuleLinesForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			// Load effective dated rows combo store
			var fringeRuleLineEfectiveDateComboStore = me.getStore('fringeLineEfectiveDateComboList');
			fringeRuleLineEfectiveDateComboStore.getProxy().setExtraParams({
				fringeLineId : selectedRecord.get('fringeLineId')
			});
			fringeRuleLineEfectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// load change of day rule detail
						me.fetchFringeRuleLineDetail(selectedRecord.get('fringeLineId'), null);
					}
				}
			});
		}		
	},

	fetchFringeRuleLineDetail : function(fringeLineId, effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'fringeLineId' : fringeLineId
			};
		} else {
			paramsObject = {
				'fringeLineId' : fringeLineId,
				'effectiveDate' : effectiveDate
			};
		}
		var fringeRuleLineDetailStore = Helper.getStoreObject('fringeRuleLinesController/getFringeRuleLineDetails', 'CapsPay.model.rules.FringeRuleLineDetail', paramsObject, false);
		fringeRuleLineDetailStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					// change of day detail data
					var fringeRuleLineDetailData = records;
					if (fringeRuleLineDetailData) {
						var effectiveDate = new Date();
						// populate the change of day detail
						for (var i = 0; i < fringeRuleLineDetailData.length; i++ ) {
							var fringeRuleLineDetailModel = Ext.create('CapsPay.model.rules.FringeRuleLineDetail');
							Ext.apply(fringeRuleLineDetailModel.data, fringeRuleLineDetailData[i].data);
							if (fringeRuleLineDetailModel.get('effectiveDate')) {
								effectiveDate = fringeRuleLineDetailModel.get('effectiveDate');// Ext.util.Format.date(new Date(fringeRuleLineDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('effectiveDate').setValue(new Date(effectiveDate));
							if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							me.lookupReference('fringleLineEffectiveForm').loadRecord(fringeRuleLineDetailModel);
							me.lookupReference('fringeLineRuleDetailForm').loadRecord(fringeRuleLineDetailModel);
						}
					}
				}
			}
		});
	},

	// saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.formFieldValues = me.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		if(me.formFieldValues.fringeRuleLineDetailDto.length > 0) {
			for(var i=0; i < me.formFieldValues.fringeRuleLineDetailDto.length; i ++ ) {
				if(me.formFieldValues.fringeRuleLineDetailDto[i].capDaily != 0 && parseFloat(me.formFieldValues.fringeRuleLineDetailDto[i].capDaily) < parseFloat(me.formFieldValues.fringeRuleLineDetailDto[i].minAmtDaily)) {
					Helper.showMessage('Information', 'Min amount daily field should not be greater than Cap Daily', null, Ext.MessageBox.INFO);
					return;
				}
			}
		}
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (me.formFieldValues.fringeLineId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information', 'That effective date already exist - select it from the drop-down before making changes', null, Ext.MessageBox.INFO);
					} else { // create new effective date
						// me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.fringeLineId);
					}
				} else { // update record
					me.save(me);
				}
			} else { // new record
				me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.fringeLineId);
			}
		}
	},

	// Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, fringeLineId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (fringeLineId != '' && fringeLineId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (fringeLineId != '' && fringeLineId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},

	updateDetailId : function(formValues, isNewRecordUnderSameFringeRuleLineId) {
		if (isNewRecordUnderSameFringeRuleLineId) {
			var fringeRuleLineDetailDto = formValues.fringeRuleLineDetailDto;
			for (var i = 0; i < fringeRuleLineDetailDto.length; i++ ) {
				fringeRuleLineDetailDto[i].fringeLineDetailId = null;
			}
		}
		return formValues;
	},

	prepareRequestObject : function() {
		var me = this;
		me.currentForm = me.lookupReference('fringeRuleLinesForm');
		me.currentGrid = me.lookupReference('fringeRuleLinesGrid');

		var fringeRuleId = me.lookupReference('gridFringeRuleCmb').getValue();
		var fringeRuleLine = me.lookupReference('fringleRuleLineInfoForm').getValues();
		if (me.lookupReference('fringeTypeCombo').getSelectedRecord())
			fringeRuleLine.fringeType = me.lookupReference('fringeTypeCombo').getSelectedRecord().get('fringeType');
		if (me.lookupReference('fringeTypeCombo').getSelectedRecord())
			fringeRuleLine.fringeSubType = me.lookupReference('fringeTypeCombo').getSelectedRecord().get('fringeSubType');
		fringeRuleLine.fringeRuleId = fringeRuleId;

		var fringeRuleLineDetails = me.lookupReference('fringeLineRuleDetailForm').getValues();

		fringeRuleLine.amount = fringeRuleLineDetails.amount;
		fringeRuleLine.multiplierCode = fringeRuleLineDetails.multiplierCode;
		fringeRuleLine.roundingCode = fringeRuleLineDetails.roundingCode;
		fringeRuleLine.minimumUnits = fringeRuleLineDetails.minimumUnits;
		fringeRuleLine.maximumUnits = fringeRuleLineDetails.maximumUnits;
		fringeRuleLine.maximumUnitsDaily = fringeRuleLineDetails.maximumUnitsDaily;
		fringeRuleLine.capDaily = fringeRuleLineDetails.capDaily;
		fringeRuleLine.capEpisode = fringeRuleLineDetails.capEpisode;
		fringeRuleLine.capProject = fringeRuleLineDetails.capProject;
		fringeRuleLine.capAnnual = fringeRuleLineDetails.capAnnual;
		fringeRuleLine.capAnnualPerClient = fringeRuleLineDetails.capAnnualPerClient;
		fringeRuleLine.maxUnitsPerWeek = fringeRuleLineDetails.maxUnitsPerWeek;
		fringeRuleLine.isShowOnCheckStub = fringeRuleLineDetails.isShowOnCheckStub;
		var effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		var expiryDate = me.lookupReference('expiryDate').getRawValue();
		fringeRuleLineDetails.effectiveDate = effectiveDate;
		fringeRuleLineDetails.expiryDate = expiryDate;
		fringeRuleLineDetails.fullShiftInHoursFrom = me.welfareDaysHeaderData.fullShiftInHoursFrom;
		fringeRuleLineDetails.fullShiftInHoursUpto =  me.welfareDaysHeaderData.fullShiftHoursUpto;
		fringeRuleLineDetails.partialShiftInHoursFrom = me.welfareDaysHeaderData.partialShiftInHoursFrom;
		fringeRuleLineDetails.partialShiftInHoursUpto = me.welfareDaysHeaderData.partialShiftInHoursUpto;
		fringeRuleLineDetails.isShift = me.lookupReference('isShift').getValue() ? 1 : 0;
		fringeRuleLineDetails.fringeLineDetailWelfareDaysDto = me.fringeLineDetailWelfareDaysList;
		var fringeRuleLineDetailsList = [];
		fringeRuleLineDetailsList.push(fringeRuleLineDetails);
		fringeRuleLine.fringeRuleLineDetailDto = fringeRuleLineDetailsList;
		me.formFieldValues = fringeRuleLine;
		return me.formFieldValues;
	},

	
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		me.formFieldValues = me.prepareRequestObject();
		me.formFieldValues.fringeLineId = null;
		var fringeRuleLineDetailDto = me.formFieldValues.fringeRuleLineDetailDto;
		for (var i = 0; i < fringeRuleLineDetailDto.length; i++ ) {
			me.formFieldValues.fringeRuleLineDetailDto[i].fringeLineDetailId = null;
		}
		// fringeRuleLineDetailDto.fringeLineId = null;
		// fringeRuleLineDetailDto.fringeLineDetailId = null;
		// code to copy record
		me.showConfirmation('Confirm that you want to duplicate this row?', 'Confirm', Helper.COPY_OPERATION, me.lookupReference('fringeRuleLinesGrid'), me.lookupReference('fringeRuleLinesForm').getForm(), me.formFieldValues);
	},

	// Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
					// clear the effective date combo
					me.lookupReference('effectiveDateList').getStore().removeAll();
				} else {
					return;
				}
			}

		});
	},

	save : function(controller) {
		var me = controller;
		if (me.currentForm.isValid()) {
			
			// update the record
			if (me.formFieldValues.fringeLineId != null && me.formFieldValues.fringeLineId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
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
								me.reloadGrid(currentGrid, currentForm);
								Ext.MessageBox.hide();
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

	onClearBtnClick : function() {
		var me = this;
		me.formFieldValues = '';
		me.fringeLineId = null;
		me.currentEffectiveDate = null;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('fringeRuleLinesForm'))[0];
		// Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('fringeRuleLinesForm'))[0];

		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			// enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('fringeRuleLinesForm').reset();
		me.lookupReference('erMatchMaxPercentField').disable();
		me.lookupReference('showOnCheckStub').disable();
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.reloadGrid(me.lookupReference('fringeRuleLinesGrid'), me.lookupReference('fringeRuleLinesForm'));
	},
	onDeleteBtnClick : function(btn) {
	       var me = this;
	       me.currentForm = me.lookupReference(me.getView().formReference);
	       me.currentGrid = me.lookupReference(me.getView().gridReference);
	       var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
	       selectedRecord.updateDatetime = null;         
	       if (selectedRecord.inUse == 1) {
	              Helper.showMessage('Error', 'Selected Fringe Rule Line is in use, Cannot delete', null, Ext.MessageBox.ERROR);
	              return;
	       } else {
	              me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	       }
	},

	onVendorNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('txtVendorName').setValue('');
			me.lookupReference('txtVendorId').setValue('');
			me.lookupReference('txtVendorNumber').setValue('');
		}
	},
	
	isIncludePensionGrossChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue) {
			me.lookupReference('includePUCheckBox').setValue(false);
		}
	},
	
	isIncludePensionUnitsChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue) {
			me.lookupReference('includePGCheckBox').setValue(false);
		}
	},
	
	onFindVendorBtnClick : function(btn) {
		// To Open the vendor search window and populate vendor list
		var me = this;
		me.fetchVendorList();
	},

	onVendorNumberEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchVendorList();
		}
	},

	fetchVendorList : function() {
		// To Open the vendor search window
		var me = this;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow');
		var vendorSearchViewController = vendorSearchWindow.getController();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if (me.lookupReference('txtVendorNumber').getValue().trim() != '') {
			vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
			var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
			vendorSearchStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue(),
				'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
			});
			vendorSearchStore.load(function(records, operation, success) {
				if (success) {
					if (vendorSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'No Vendors found for me criteria.', null, Ext.MessageBox.ERROR);
					} else if (vendorSearchStore.getCount() == 1) {
						var selectedRecord = vendorSearchStore.getAt(0);
						me.lookupReference('txtVendorNumber').setValue(selectedRecord.get('vendorNumber'));
						me.lookupReference('txtVendorName').setValue(selectedRecord.get('vendorName'));
						me.lookupReference('txtVendorId').setValue(selectedRecord.get('vendorId'));
						// close the window
						vendorSearchWindow.destroy();
					}
				}
			});
		}
		// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	},
	isValidContent : function() {
		var me = this;
		var payToEmployee = me.lookupReference('payToEmployeeCheckBox').getValue() ? 1 : 0;
		var billToClient = me.lookupReference('billToClientCheckBox').getValue() ? 1 : 0;
		var payTypeCodeField = me.lookupReference('payTypeCodeField');
		var fringeTypeCombo = me.lookupReference('fringeTypeCombo');
		var includeHoliday = me.lookupReference('includeHolidayCheckBox').getValue() ? 1 : 0;
		var includeVacation = me.lookupReference('includeVacationCheckBox').getValue() ? 1 : 0;
		var includeGross = me.lookupReference('includeGrossCheckBox').getValue() ? 1 : 0;
		var fringeAmountField = me.lookupReference('fringeAmountField');
		var txtVendorNumber = me.lookupReference('txtVendorNumber');

		if ((payToEmployee != 1) && ((txtVendorNumber.getRawValue().length > 0) && (me.lookupReference('txtVendorId').getValue() < 1))) {
			Helper.showMessage('Error', "You must select a valid Vendor Number", null, Ext.MessageBox.ERROR);
			fringeAmountField.focus();
			return false;
		}

		if (fringeAmountField.getValue().length < 1) {
			Helper.showMessage('Error', "You must enter an amount for the fringe calculation", null, Ext.MessageBox.ERROR);
			fringeAmountField.focus();
			return false;
		}

		if ((includeHoliday != 1) && (includeVacation != 1) && (includeGross != 1)) {
			Helper.showMessage('Error', "You must include at least one type of payment", null, Ext.MessageBox.ERROR);
			me.lookupReference('includeHolidayCheckBox').focus();
			return false;
		}

		if ((payToEmployee == 1) && (!payTypeCodeField.getRawValue().trim().startsWith("FR-"))) {
			Helper.showMessage('Error', "Pay Type Code must start with 'FR-'", null, Ext.MessageBox.ERROR);
			payTypeCodeField.focus();
			return false;
		}

		if ((payToEmployee == 1) && (payTypeCodeField.getRawValue().trim().length < 1)) {
			Helper.showMessage('Error', 'You must enter a Pay Type Code for an Employee Fringe.', null, Ext.MessageBox.ERROR);
			payTypeCodeField.focus();
			return false;
		}

		if ((payToEmployee == 1) && (billToClient == 1)) {
			Helper.showMessage('Error', "You cannot check both 'pay to employee' and 'bill to client'", null, Ext.MessageBox.ERROR);
			fringeTypeCombo.focus();
			return false;
		}

		return true;
	},

	// used this viewmodel initialization function to disable the save
	// button when viewmodel is initializing
	initViewModel : function(viewModel) {
		var me = this;
		me.enableDisableButtons(true);
	},
	enableDisableButtons : function(isEnabled) {
		var me = this;
		me.lookupReference('erMatchMaxPercentField').disable();
		me.lookupReference('showOnCheckStub').disable();
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(isEnabled);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(isEnabled);
		}
	},
	
	onBillToClientSelected : function(field, newValue, oldValue) {
		var me = this;
		me.checkErMatchMaxPercent();
	},

    onMultiplierCodeChange: function (cmb, record, eOpts) {
        var me = this;
        if(cmb.getSelectedRecord() != null){
			me.checkErMatchMaxPercent();
		}
    },

	onFringeTypeChange : function(cmb, record, eOpts) {
		var me = this;
		if(cmb.getSelectedRecord() != null){
			me.checkErMatchMaxPercent();
		}
	},

	onInfoOnlySelected : function(field, newValue, oldValue) {
		var me = this;
		me.checkErMatchMaxPercent();
	},

	checkErMatchMaxPercent : function() {
		var me = this;
		var billToClient = me.lookupReference('billToClientCheckBox').getValue() ? 1 : 0;
		var isInfoOnly = me.lookupReference('infoOnlyCheckBox').getValue() ? 1 : 0;
		var fringeType401k = me.lookupReference('fringeTypeCombo').selection != null ? me.lookupReference('fringeTypeCombo').selection.data.is401k : 0;
		var multiplierCode = me.lookupReference('multiplierCodeCombo').selection != null ? me.lookupReference('multiplierCodeCombo').selection.data.multiplierCode : '';
		if((billToClient == 1 || isInfoOnly == 1) && fringeType401k == 1 && (multiplierCode == 'STNGHWG' || multiplierCode == 'TTGROSS')){
			me.lookupReference('erMatchMaxPercentField').enable();
			me.lookupReference('showOnCheckStub').enable();
		}else{
			me.lookupReference('erMatchMaxPercentField').disable();
			me.lookupReference('showOnCheckStub').disable();
		}
	},
	onAddShiftBtnClick : function (btn) {
		var me = this;
	me.shiftsWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow');
	},
	onSaveShiftsBtnClick : function (btn) {
		var me = this;
		var shiftRecords = me.lookupReference('fringeRuleLinesShiftsGrid').getStore().data.items;
		//me.fringeLineDetailWelfareDaysList = [];
		for(var i=0;i<shiftRecords.length;i++){
			shiftRecords[i].data.fringeLineDetailId = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data.fringeLineDetailId;
			shiftRecords[i].data.isDeleted = 0;
			shiftRecords[i].data.updatedBy = Helper.getLoginUserId();
			shiftRecords[i].data.updatedDatetime = new Date();
			me.fringeLineDetailWelfareDaysList.push(shiftRecords[i].data);
		}
		//me.welfareDaysHeaderData = {};
		me.welfareDaysHeaderData.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
		me.welfareDaysHeaderData.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
		me.welfareDaysHeaderData.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
		me.welfareDaysHeaderData.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
	},
	onShiftsAfterRender : function (grid) {
		var me = this;
		var firngeGirdItem = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data;
		me.lookupReference('fullShiftDurationInHoursFrom').setValue(firngeGirdItem.fullShiftInHoursFrom);
		me.lookupReference('fullShiftDurationInHoursUpto').setValue(firngeGirdItem.fullShiftInHoursUpto);
		me.lookupReference('partialShiftDurationInHoursFrom').setValue(firngeGirdItem.partialShiftInHoursFrom);
		me.lookupReference('partialShiftDurationInHoursUpto').setValue(firngeGirdItem.partialShiftInHoursUpto);
		var welfareDaysStore = me.getStore('getFringeLineDetailWelfareDays');

		Helper.getStoreObject('fringeRuleLinesController/getFringeLineDetailWelfareDays', 'CapsPay.model.rules.FringeLineDetailWelfareDays', {
			'fringeLineDetailId' : firngeGirdItem.fringeLineDetailId
		}, false).load(function(records, operation, success) {
			if (success) {
				if (records.length != 0) {
					me.lookupReference('fringeRuleLinesShiftsGrid').getStore().loadData(records);
				} else {
					// insert 5 empty rows if there is no welfare days data available
					for (var i = 0; i < 5; i++) {
						me.lookupReference('fringeRuleLinesShiftsGrid').getStore().insert(i, Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays'));
					}
				}
			} else {
				Ext.Msg.alert('Error', 'Error while fetching welfare days');
			}
		});
	/*	welfareDaysStore.load(function(records, operation, success) {
			if (success) {
				if(records.length != 0 ){
					me.lookupReference('fringeRuleLinesShiftsGrid').getStore().loadData(records);
				}else{
					// insert 5 empty rows if there is no welfare days data available
					for(var i=0;i<5;i++){
						me.lookupReference('fringeRuleLinesShiftsGrid').getStore().insert(i, Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays'));
					}
				}
			}else{
				Ext.Msg.alert('Error', 'Error while fetching welfare days');
			}
		});*/
	}
});
