/**
 * Timecard deduction view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.deduction.DeductionController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-deduction-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	timecardController : null,
	timecardHeaderId : null,
	defaultDeductionDate : null,
	batchStatus : null,
	isNegativeTimeCard : false,

	onDeductionViewRender : function() {
		var me = this;
		if (!Helper.isInternalUser()) {
			me.lookupReference('clientProdjobNumberCombo').hide();
		} else {
			me.lookupReference('clientProdjobNumberCombo').show();
			var clientProdJobNumberStore = me.getStore('clientProdJobNumberComboList');
			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : Helper.getClientId(),
				'projectId' : Helper.getProjectId(),
				'batchId' : Helper.getBatchId()
			});
			clientProdJobNumberStore.load(function(records, operation, success) {
				if (success) {
					if (me.lookupReference('clientProdjobNumberCombo').getStore().getCount() <= 0) {
						me.lookupReference('clientProdjobNumberCombo').hide();
					}
				}
			});
		}
		me.lookupReference('deleteButton').disable();

		if (me.defaultDeductionDate != null) {
			me.lookupReference('deductionDateField').setValue(me.defaultDeductionDate);
		}
		me.lookupReference('deductionTypeCombo').show();
		me.lookupReference('deductionTypeCombo').enable();
		// Helper.setTrackingKeys(me);
	},
	onVendorNumberChange : function(field, newValue, oldValue) {
		var me = this;
		if (newValue.length <= 0) {
			me.lookupReference('txtVendorName').setValue('');
			me.lookupReference('txtVendorId').setValue('');
			me.lookupReference('txtVendorNumber').setValue('');
		}
	},
	onDeductionTypeSelect : function(combo, record) {
		var me = this;
		me.lookupReference('dspDescription').setValue(record.get('description'));
		me.lookupReference('calculatedOnCombo').setValue(record.get('calculateOn'));
		me.lookupReference('calculateByCombo').setValue(record.get('calculateBy'));

		if (record.get('isBillableDeduction') == 1) {
			me.lookupReference('billableDeduction').setValue('Yes');
			me.lookupReference('trackingKeysFieldSet').show();
			Helper.setTrackingKeys(me);
		} else {
			me.lookupReference('billableDeduction').setValue('No');
			me.lookupReference('trackingKeysFieldSet').hide();
		}
		var preTax = record.get('isPreTax');
		var zeroNet = me.lookupReference('zeroNetCheckBox');

		if (preTax === 'Y' || preTax === true  || preTax == 1) {
			// Pretax deduction - disable Zero Net Check but keep its value from DB.
			zeroNet.setDisabled(true);
		} else {
			zeroNet.setDisabled(false);
		}
	},

	onZeroNetChange : function(field, newVal, oldVal) {
		var me = this;
		if (me.lookupReference('zeroNetCheckBox').getValue()) {
			me.lookupReference('calculatedOnCombo').setValue('F');
			me.lookupReference('calculatedOnCombo').disable();
			me.lookupReference('calculateByCombo').setValue('F');
			me.lookupReference('calculateByCombo').disable();
			me.lookupReference('rateField').setValue('0.00');
			me.lookupReference('rateField').disable();
			me.lookupReference('amountField').setValue('0.00');
		} else {
			me.lookupReference('rateField').enable();
			// me.lookupReference('calculatedOnCombo').enable();
			if (me.lookupReference('calculatedOnCombo').getValue() == 'F') {
				me.lookupReference('calculateByCombo').setValue('F');
				me.lookupReference('calculateByCombo').disable();
			} else {
				// me.lookupReference('calculateByCombo').enable();
			}
		}
	},

	onCalculateOnSelect : function(combo, record) {
		var me = this;
		if (combo.getValue() == "F" || me.lookupReference('zeroNetCheckBox').getValue()) {
			me.lookupReference('calculateByCombo').setValue('F');
			me.lookupReference('calculateByCombo').disable();
		} else {
			// me.lookupReference('calculateByCombo').enable();
		}
	},

	onDeductionSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		var isFinalized = Helper.getInvoiceGroupFinalizeStatusByBatchId(Helper.getBatchId());
		me.currentForm = me.lookupReference('timecardDeductionForm');
		if (selectedRecord != undefined) {

			if (selectedRecord.get('calculatedOn') == "F" || selectedRecord.get('isZeroNetCheck')) {
				me.lookupReference('calculateByCombo').setValue('F');
				me.lookupReference('calculateByCombo').disable();
			} /*
				 * else { me.lookupReference('calculateByCombo').enable(); }
				 */

			if (selectedRecord.get('timecardDeductionType') == "EOR" || selectedRecord.get('timecardDeductionType') == "UNION") {
				me.lookupReference('deductionTypeCombo').disable();
				// me.lookupReference('dspDescription').disable();
			} else {
				me.lookupReference('deductionTypeCombo').enable();
			}

			/*
			 * if(((selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0) || (selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0)) && (selectedRecord.get('batchType').toLowerCase() !=
			 * 'adjustment') ) { me.lookupReference('calculatedOnCombo').disable(); } else { me.lookupReference('calculatedOnCombo').enable(); }
			 */
			if (selectedRecord.get('isBillableDeduction') == 1) {
				me.lookupReference('trackingKeysFieldSet').show();
				Helper.setTrackingKeys(me);
			} else {
				me.lookupReference('trackingKeysFieldSet').hide();
			}
			if (selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0 && selectedRecord.get('batchType').toLowerCase() != 'adjustment') {
				me.lookupReference('saveButton').disable();
				me.lookupReference('deleteButton').disable();
			} else {
				if (me.timecardController.isOpen(me.batchStatus) && Permission.isUserAuthorized("PcWorkBatch",null)) {
					me.lookupReference('saveButton').enable();
					me.lookupReference('deleteButton').enable();
				} else {
					me.lookupReference('saveButton').disable();
					me.lookupReference('deleteButton').disable();
				}
			}
			me.currentForm.loadRecord(selectedRecord);
			if (selectedRecord.get('timecardDeductionType') == "UNION") {
				me.lookupReference('deductionTypeCombo').setRawValue(selectedRecord.get('deductionType'));
			}
			if (selectedRecord.get('calculatedOn') == "F" || selectedRecord.get('isZeroNetCheck')) {
				me.lookupReference('calculateByCombo').setValue('F');
				me.lookupReference('calculateByCombo').disable();
			} /*
				 * else { me.lookupReference('calculateByCombo').enable(); }
				 */

			if (selectedRecord.get('isBillableDeduction') == 1) {
				me.lookupReference('billableDeduction').setValue(selectedRecord.get('isBillableDeduction') == 1 ? 'Yes' : 'No');
			}

		var preTax = selectedRecord.get('isPreTax');
		var zeroNet = me.lookupReference('zeroNetCheckBox');

		if (preTax === 'Y' || preTax === true  || preTax == 1) {
			// Pretax deduction - disable Zero Net Check but keep its value from DB
			zeroNet.setDisabled(true);
		} else {
			zeroNet.setDisabled(false);
		}
	} else {
		me.lookupReference('deleteButton').disable();
	}
		if(Helper.isInternalUser() && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('CcEditSaveCostCodes_RW', null))){
			if(me.lookupReference('saveButton').disabled && selectedRecord.get('isBillableDeduction') == 1 && isFinalized == 1){
				me.lookupReference('saveCCButton').enable(); 
			}
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		if (me.timecardController.isOpen(me.batchStatus)) {
			me.lookupReference('saveButton').enable();
			me.lookupReference('deleteButton').enable();
			me.lookupReference('timecardDeductionForm').reset();
		} else {
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
		me.lookupReference('deductionTypeCombo').enable();
		// me.lookupReference('calculatedOnCombo').enable();
		if (me.isNegativeTimeCard == true) {
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
	},
		
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.timecardHeaderId = me.timecardHeaderId;
		formFieldValues.calculatedOn = me.lookupReference('calculatedOnCombo').getValue();
		formFieldValues.calculateBy = me.lookupReference('calculateByCombo').getValue();
		formFieldValues.deductionTypeId = me.lookupReference('deductionTypeCombo').getValue();
		formFieldValues.deductionType = me.lookupReference('dspDescription').getValue();
		formFieldValues.wireTemplateId = me.lookupReference('wireTemplateId').getValue();
		var selectedRecord = me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0];
		if (selectedRecord && (selectedRecord.get('timecardDeductionType') == "EOR" || selectedRecord.get('timecardDeductionType') == "UNION")) {
			if (formFieldValues.deductionType == selectedRecord.get('deductionType')) {
				formFieldValues.deductionTypeId = selectedRecord.get('deductionTypeId');
			}
		}
		
		if (formFieldValues.calculatedOn == "F" || formFieldValues.isZeroNetCheck == 1) {
			formFieldValues.calculateBy = "F";
		}
		formFieldValues.description = me.lookupReference('deductionTypeCombo').getRawValue();
		var regExp1 = null;
		if (Helper.getCurrentProjectData().isAllowSpecialCharacterTKValues == 0 && Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == 0) {
			regExp1 = /^[a-zA-Z0-9]*$/;
		} else {
			regExp1 = /^[-a-zA-Z0-9._]*$/;
		}
		
		if (Helper.getClientType() == 'COMMERCIAL' && me.isOneDaySag != 1) {
			if (!regExp1.test(formFieldValues.tk1Value)) {
				isValid = false;
				Helper.showMessage('Error', "Please Enter Valid #AICP Number" , null, Ext.MessageBox.ERROR);
				return;
			}
		}
		if (formFieldValues.isNotTaken == 1 && (formFieldValues.note == undefined || formFieldValues.note == "" || formFieldValues.note.length < 1)) {
			Helper.showMessage('Error', "You must enter a Note when Deduction is not taken", null, Ext.MessageBox.ERROR);

		} else if (me.currentForm.isValid() && me.isRateValid()) {
			formFieldValues = Helper.prefixTrackingKeySet(formFieldValues);
			
			if (formFieldValues.timecardHeaderId == null || formFieldValues.timecardHeaderId == 0) {
				var timecardDeduction = Ext.create('CapsPay.model.timecard.Deduction');
				Ext.apply(timecardDeduction.data, formFieldValues);
				var deductionStore = me.lookupReference('deductionWindowGrid').getStore();
				if (timecardDeduction.get('calculatedOn') == 'F') {
					timecardDeduction.set('amount', timecardDeduction.get('calculateRate'));
				}
				if (formFieldValues.updateCount == "") {
					timecardDeduction.set('timecardDeductionId', 0);
					timecardDeduction.set('updateDatetime', null);
					delete timecardDeduction.data.id;
					deductionStore.add(timecardDeduction.data);
					delete timecardDeduction.data.id;
					me.timecardController.tempDeductionList.push(timecardDeduction.data);
				} else {
					var selectedIndex = me.lookupReference('deductionWindowGrid').getSelectionModel().selectionStartIdx;
					deductionStore.removeAt(selectedIndex);
					delete timecardDeduction.data.id;
					timecardDeduction.set('timecardDeductionId', 0);
					timecardDeduction.set('updateDatetime', null);
					deductionStore.add(timecardDeduction.data);
					delete timecardDeduction.data.id;
					me.timecardController.tempDeductionList.splice(selectedIndex, 1);
					me.timecardController.tempDeductionList.push(timecardDeduction.data);
				}
				me.onClearBtnClick();

			} else {
				if (formFieldValues.timecardDeductionId != null && formFieldValues.timecardDeductionId != '') { // update the record
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
				} else { // new record saving
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
				}
				me.getDeductionList(me.timecardHeaderId);
			}
		}
	},

	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		if (me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0] != undefined) {
			var selectedRecord = me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0].data;
			if (selectedRecord.isOneTimeDeduction == 1 || selectedRecord.timecardDeductionId == 0) {
				if (!me.currentForm.isValid()) {
					return;
				}
				formFieldValues.deleted = 1;
				delete selectedRecord.id;
				selectedRecord.updateDatetime = null;
				Ext.Msg.show({
					title : 'Confirm',
					msg : 'Are you sure you want to delete this row?',
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							if (selectedRecord.timecardDeductionId == 0) {
								var deductionStore = me.lookupReference('deductionWindowGrid').getStore();
								var selectedIndex = me.lookupReference('deductionWindowGrid').getSelectionModel().selectionStartIdx;
								deductionStore.removeAt(selectedIndex);
								me.timecardController.tempDeductionList.splice(selectedIndex, 1);
								me.onClearBtnClick();
							} else {
								// Showing the progress bar
								me.showProgressWindow('Updating, please wait...', 'Updating...');
								// submiting the record
								selectedRecord.deleted = formFieldValues.deleted;
								me.submitFormDetails(Helper.DELETE_OPERATION, me.currentGrid, me.currentForm, selectedRecord, false);
							}
						} else {
							return;
						}
					}

				});
				/*
				 * formFieldValues.timecardHeaderId = me.timecardHeaderId; this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, me.currentGrid, me.currentForm, formFieldValues, false);
				 */
			} else {
				Helper.showMessage('Information', "You can only delete One-Time Deductions on this screen, use the 'Not Taken' Checkbox to disable a regular Deduction for this Timecard", null, Ext.MessageBox.INFO);
			}
		}
	},

	/* function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (currentGrid.modelName != undefined) {
							var modelObj = Ext.create(currentGrid.modelName);
							// copy all record data to model object
							Ext.apply(modelObj.data, record);
							var uniqueFieldNameToSearch = modelObj.getIdProperty();
							var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
							me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
							me.reloadGrid(currentGrid, currentForm);
						} else {
							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	isRateValid : function() {
		var me = this;
		if (me.lookupReference('rateField').getValue() == null) {
			Helper.showMessage('Error', "You must enter a Rate", null, Ext.MessageBox.INFO);
			return false;
		}
		if (me.lookupReference('billableDeduction').getValue() == 'Yes') {
			var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
			if ((trackingKeyRecord.tk1Req == '1') && (me.lookupReference('tk1Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk1Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk1Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk2Req == '1') && (me.lookupReference('tk2Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk2Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk2Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk3Req == '1') && (me.lookupReference('tk3Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk3Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk3Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk4Req == '1') && (me.lookupReference('tk4Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk4Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk4Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk5Req == '1') && (me.lookupReference('tk5Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk5Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk5Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk6Req == '1') && (me.lookupReference('tk6Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk6Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk6Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk7Req == '1') && (me.lookupReference('tk7Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk7Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk7Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk8Req == '1') && (me.lookupReference('tk8Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk8Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk8Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk9Req == '1') && (me.lookupReference('tk9Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk9Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk9Name').focus();
				return false;
			}
			if ((trackingKeyRecord.tk10Req == '1') && (me.lookupReference('tk10Name').getValue() == '')) {
				Helper.showMessage('Error', me.lookupReference('tk10Name').getFieldLabel() + " tracking key is required.", me.getView(), Ext.MessageBox.INFO);
				me.lookupReference('tk10Name').focus();
				return false;
			}
		}

		return true;
	},

	onRefreshListBtnClick : function(btn) {
		var me = this;
		me.lookupReference('deleteButton').disable();
		me.lookupReference('timecardDeductionForm').reset();
		me.getDeductionList(me.timecardHeaderId);
		me.lookupReference('deductionTypeCombo').enable();
		// me.lookupReference('calculatedOnCombo').enable();
		if (me.isNegativeTimeCard == true) {
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
	},
	onCloseBtnClick : function(btn) {
		var me = this;
		me.getView().destroy();
	},
	onDeductionTypeLoad : function(deductionTypeStore) {
		var me = this;
		if (deductionTypeStore.getCount() > 0) {
			var selectedRecord = deductionTypeStore.getAt(0);
			var deductionTypeCombo = me.lookupReference('deductionTypeCombo');
			deductionTypeCombo.select(selectedRecord);
			deductionTypeCombo.fireEvent('select', deductionTypeCombo, selectedRecord);
		}
	},
	getDeductionList : function(timecardHeaderId) {
		var me = this;
		if (timecardHeaderId != null && timecardHeaderId >= 0) {
			var deductionListStore = me.getStore('timecardDeductionList');
			deductionListStore.getProxy().setExtraParams({
				'timecardHeaderId' : timecardHeaderId
			});

			deductionListStore.load();
		}
		me.lookupReference('calculatedOnCombo').disable();
		me.lookupReference('calculateByCombo').disable();

	},
	onVendorEnter : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			// open vendor name search window
			me.openVendorSearchWindow();
		}
	},
	onFindVendorBtnClick : function(btn) {
		// open vendor name search window
		var me = this;
		me.openVendorSearchWindow();
	},

	openVendorSearchWindow : function() {
		var me = this;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow');
		var vendorSearchViewController = vendorSearchWindow.getController();
		if (me.lookupReference('txtVendorNumber').getValue()) {
			if (me.lookupReference('txtVendorNumber').getValue().trim() != '') {
				vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
				var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
				vendorSearchStore.getProxy().setExtraParams({
					'eorId' : sessionStorage.getItem("tc_eorId"),
					'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
				});
				vendorSearchStore.load(function(records, operation, success) {
					if (success) {
						if (vendorSearchStore.getCount() == 0) {
							Helper.showMessage('Error', 'No Vendors found for this criteria.', null, Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
		// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	},
	onSaveCCClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		var formFieldValues = me.currentForm.getValues();
		
		if (Helper.getCurrentProjectData().isAllowSpecialCharacterTKValues == 0 && Helper.getCurrentClientData().isAllowSpecialCharacterTKValues == 0) {
			regExp1 = /^[a-zA-Z0-9]*$/;
		} else {
			regExp1 = /^[-a-zA-Z0-9._]*$/;
		}
		
		
		if(me.isRateValid()){
			formFieldValues = Helper.prefixTrackingKeySet(formFieldValues);
			if (Helper.getClientType() == 'COMMERCIAL' && me.isOneDaySag != 1) {
				if (!regExp1.test(formFieldValues.tk1Value)) {
					isValid = false;
					Helper.showMessage('Error', "Please Enter Valid #AICP Number" , null, Ext.MessageBox.ERROR);
					return;
				}
			}
		}
		
			var paramsObject = {
			timecardHeaderId : me.timecardHeaderId,
			timecardDeductionId : (formFieldValues.timecardDeductionId != "" ? formFieldValues.timecardDeductionId : null),
			
			tk1Value : formFieldValues.tk1Value != "" ? formFieldValues.tk1Value : null,
			tk2Value : formFieldValues.tk2Value != "" ? formFieldValues.tk2Value : null,
    		tk3Value : formFieldValues.tk3Value != "" ? formFieldValues.tk3Value : null,
    		tk4Value : formFieldValues.tk4Value != "" ? formFieldValues.tk4Value : null,
    		tk5Value : formFieldValues.tk5Value != "" ? formFieldValues.tk5Value : null,
    		tk6Value : formFieldValues.tk6Value != "" ? formFieldValues.tk6Value : null,
    		tk7Value : formFieldValues.tk7Value != "" ? formFieldValues.tk7Value : null,
    		tk8Value : formFieldValues.tk8Value != "" ? formFieldValues.tk8Value : null,
    		tk9Value : formFieldValues.tk9Value != "" ? formFieldValues.tk9Value : null,
    		tk10Value : formFieldValues.tk10Value != "" ? formFieldValues.tk10Value : null,
    		
    		userId : Helper.getLoginUserId()
    		
		};
		
		Ext.Ajax.request({
				url : "deductionController/saveModifiedTkValues",
				timeout : 360000,
				method : 'POST',
				jsonData : paramsObject,
				success : function(response) {
					try {
						var obj = Ext.decode(response.responseText);
						if(obj.msg!=null){
							me.lookupReference('timecardDeductionForm').reset();
							me.getDeductionList(me.timecardHeaderId);
							Ext.Msg.alert(obj.status, obj.msg);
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
	}
	
});