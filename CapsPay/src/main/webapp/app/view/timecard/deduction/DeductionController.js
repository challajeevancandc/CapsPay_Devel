/**
 * Timecard deduction view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.deduction.DeductionController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-deduction-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	timecardController : null,
	timecardHeaderId : null,
	defaultDeductionDate : null,
	batchStatus : null,
	
	onDeductionViewRender : function() {
		var me = this;
		if(!Helper.isInternalUser()) {
			me.lookupReference('clientProdjobNumberCombo').hide();
		} else {
			me.lookupReference('clientProdjobNumberCombo').show();
			var clientProdJobNumberStore = me.getStore('clientProdJobNumberComboList');
			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : Helper.getClientId(),
				'projectId' :  Helper.getProjectId(),
				'batchId' : Helper.getBatchId()
			});
			clientProdJobNumberStore.load(function(records, operation,success){
				if(success) {
					if(me.lookupReference('clientProdjobNumberCombo').getStore().getCount() <= 0) {
						me.lookupReference('clientProdjobNumberCombo').hide();
					}
				}
			});
		}
//		Helper.setTrackingKeys(me);
		/*if (me.timecardController.isOpen(me.batchStatus)) {
			me.lookupReference('clearButton').enable();
			me.lookupReference('saveButton').enable();
		}
		else {
			me.lookupReference('clearButton').disable();
			me.lookupReference('saveButton').disable();
		}*/
		me.lookupReference('deleteButton').disable();
		
		if (me.defaultDeductionDate != null) {
			me.lookupReference('deductionDateField').setValue(me.defaultDeductionDate);
		}
		me.lookupReference('deductionTypeCombo').show();
		me.lookupReference('deductionTypeCombo').enable();
//		Helper.setTrackingKeys(me);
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
		
		if(record.get('isBillableDeduction') == 1) {
			me.lookupReference('billableDeduction').setValue('Yes');
			me.lookupReference('trackingKeysFieldSet').show();
			Helper.setTrackingKeys(me);
		} else {
			me.lookupReference('billableDeduction').setValue('No');
			me.lookupReference('trackingKeysFieldSet').hide();
		}
	},
	
	onZeroNetChange : function(field, newVal, oldVal) {
		var me = this;
		if(me.lookupReference('zeroNetCheckBox').getValue()) {
			me.lookupReference('calculatedOnCombo').setValue('F');
			me.lookupReference('calculatedOnCombo').disable();
			me.lookupReference('calculateByCombo').setValue('F');
			me.lookupReference('calculateByCombo').disable();
			me.lookupReference('rateField').setValue('0.00');
			me.lookupReference('rateField').disable();
			me.lookupReference('amountField').setValue('0.00');
		} else {
			me.lookupReference('rateField').enable();
			//me.lookupReference('calculatedOnCombo').enable();
			if(me.lookupReference('calculatedOnCombo').getValue() == 'F') {
				me.lookupReference('calculateByCombo').setValue('F');			
				me.lookupReference('calculateByCombo').disable();
			} else {
				//me.lookupReference('calculateByCombo').enable();
			}
		}
	},
	
	onCalculateOnSelect : function(combo, record) {	
		var me = this;
		if(combo.getValue() == "F" || me.lookupReference('zeroNetCheckBox').getValue()) {
			me.lookupReference('calculateByCombo').setValue('F');
			me.lookupReference('calculateByCombo').disable();
		} else {
			//me.lookupReference('calculateByCombo').enable();
		}
	},
	
	onDeductionSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		if(selectedRecord != undefined) {
			
			if(selectedRecord.get('calculatedOn') == "F" || selectedRecord.get('isZeroNetCheck')) {
				me.lookupReference('calculateByCombo').setValue('F');
				me.lookupReference('calculateByCombo').disable();
			} /*else {
				me.lookupReference('calculateByCombo').enable();
			}*/
			
			if (selectedRecord.get('timecardDeductionType') == "EOR" || selectedRecord.get('timecardDeductionType') == "UNION") {
				me.lookupReference('deductionTypeCombo').disable();
//				me.lookupReference('dspDescription').disable();
			} else {
				me.lookupReference('deductionTypeCombo').enable();
			}

			/*if(((selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0) ||
					(selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0)) && (selectedRecord.get('batchType').toLowerCase() != 'adjustment')
			) {
				me.lookupReference('calculatedOnCombo').disable();
			} else {
				me.lookupReference('calculatedOnCombo').enable();
			}*/
			if (selectedRecord.get('isBillableDeduction') == 1) {
				me.lookupReference('trackingKeysFieldSet').show();
				Helper.setTrackingKeys(me);
			} else {
				me.lookupReference('trackingKeysFieldSet').hide();
			}
			if(selectedRecord.get('contractUnionDeductionId') != null && selectedRecord.get('contractUnionDeductionId') > 0 && selectedRecord.get('batchType').toLowerCase() != 'adjustment') {
				me.lookupReference('saveButton').disable();
				me.lookupReference('deleteButton').disable();
			} else {	
				if(me.timecardController.isOpen(me.batchStatus)) {
					me.lookupReference('saveButton').enable();
					me.lookupReference('deleteButton').enable();
				} else {
					me.lookupReference('saveButton').disable();
					me.lookupReference('deleteButton').disable();
				}
			}
			me.currentForm.loadRecord(selectedRecord);
			
			if(selectedRecord.get('calculatedOn') == "F" || selectedRecord.get('isZeroNetCheck')) {
				me.lookupReference('calculateByCombo').setValue('F');
				me.lookupReference('calculateByCombo').disable();
			} /*else {
				me.lookupReference('calculateByCombo').enable();
			}*/
			
			if(selectedRecord.get('isBillableDeduction') == 1) {
				me.lookupReference('billableDeduction').setValue(selectedRecord.get('isBillableDeduction') == 1 ? 'Yes' : 'No');
			}
		} else {
			me.lookupReference('deleteButton').disable();
		}
	},
	
			
	onClearBtnClick : function(btn) {
		var me = this;
		if(me.timecardController.isOpen(me.batchStatus)) {
			me.lookupReference('saveButton').enable();
			me.lookupReference('deleteButton').enable();
			me.lookupReference('timecardDeductionForm').reset();
		} else{
			me.lookupReference('saveButton').disable();
			me.lookupReference('deleteButton').disable();
		}
		me.lookupReference('deductionTypeCombo').enable();
//		me.lookupReference('calculatedOnCombo').enable();
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.timecardHeaderId = me.timecardHeaderId;
		formFieldValues.calculatedOn = me.lookupReference('calculatedOnCombo').getValue();
		formFieldValues.calculateBy = me.lookupReference('calculateByCombo').getValue();
//		formFieldValues.deductionType = me.lookupReference('calculatedOnCombo').getValue();
		
		if(formFieldValues.calculatedOn == "F" || formFieldValues. isZeroNetCheck == 1) {
			formFieldValues.calculateBy = "F";
		}
		formFieldValues.description =  me.lookupReference('deductionTypeCombo').getRawValue();
		if (me.currentForm.isValid() && me.isRateValid()) {
			if (formFieldValues.timecardDeductionId != null && formFieldValues.timecardDeductionId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false);
			}	
			me.getDeductionList(me.timecardHeaderId);
		}
	},
	
	isRateValid : function() {
		var me = this;
		if (me.lookupReference('rateField').getValue() == null) {
			Helper.showMessage('Error', "You must enter a Rate", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},
	
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('timecardDeductionForm');
		me.currentGrid = me.lookupReference('deductionWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		if (me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0] != undefined) {
			var selectedRecord  = me.lookupReference('deductionWindowGrid').getSelectionModel().getSelection()[0].data;
			if(selectedRecord.isOneTimeDeduction == 1) {
				if (!me.currentForm.isValid()) {
					return;
				}
				formFieldValues.deleted = 1;
				formFieldValues.timecardHeaderId = me.timecardHeaderId;
				this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, me.currentGrid, me.currentForm, formFieldValues, false);
			} else {
				Helper.showMessage('Information', "You can only delete One-Time Deductions on this screen, use the 'Not Taken' Checkbox to disable a regular Deduction for this Timecard", null, Ext.MessageBox.INFO);
			}
		} 
	},
	onRefreshListBtnClick : function(btn) {
		var me= this;
		me.lookupReference('deleteButton').disable();
		me.lookupReference('timecardDeductionForm').reset();
		me.getDeductionList(me.timecardHeaderId);
		me.lookupReference('deductionTypeCombo').enable();
//		me.lookupReference('calculatedOnCombo').enable();
	},
	onCloseBtnClick : function(btn) {
		var me= this;
		me.getView().destroy();
	},
	onDeductionTypeLoad : function(deductionTypeStore) {
		var me = this;
		if(deductionTypeStore.getCount() > 0) {
			var selectedRecord = deductionTypeStore.getAt(0);
			var deductionTypeCombo = me.lookupReference('deductionTypeCombo');
			deductionTypeCombo.select(selectedRecord);
			deductionTypeCombo.fireEvent('select',deductionTypeCombo,selectedRecord);
		}
	},
	getDeductionList : function(timecardHeaderId) {
		var me = this;
		if(timecardHeaderId != null && timecardHeaderId >= 0) {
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
		if(e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			//open vendor name search window
			me.openVendorSearchWindow();
		}
	},
	onFindVendorBtnClick : function(btn) {
		//open vendor name search window
		var me = this;
		me.openVendorSearchWindow();
	},
	
	openVendorSearchWindow : function() {
		var me = this ;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow');
    	var vendorSearchViewController = vendorSearchWindow.getController();
		if(me.lookupReference('txtVendorNumber').getValue()){
			if(me.lookupReference('txtVendorNumber').getValue().trim() != '') {
				vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
				var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
				vendorSearchStore.getProxy().setExtraParams({
					'eorId' : sessionStorage.getItem("tc_eorId"),
					'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
				});
				vendorSearchStore.load(function(records,operation,success) {
					if(success){
						if(vendorSearchStore.getCount() == 0){
							Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
    	// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	}/*,
	
	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if(trackingKeyRecord != undefined ) {
			if (trackingKeyRecord.setName.toUpperCase() != 'NONE') {
				if(trackingKeyRecord.tk1Allow == 1) {
					if(trackingKeyRecord.tk1Req != null && trackingKeyRecord.tk1Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk1Name)) {
						me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk1Name').allowBlank = false;
					} else {
						me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					}
					me.lookupReference('tk1Column').setText(trackingKeyRecord.tk1Name);
					me.lookupReference('tk1Name').show();
					me.lookupReference('tk1Column').show();
				} else {
					me.lookupReference('tk1Name').hide();
					me.lookupReference('tk1Column').hide();
				}
				if(trackingKeyRecord.tk2Allow == 1) {
					if(trackingKeyRecord.tk2Req != null && trackingKeyRecord.tk2Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk2Name)) {
						me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk2Name').allowBlank = false;
					} else {
						me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
					}
					me.lookupReference('tk2Column').setText(trackingKeyRecord.tk2Name);
					me.lookupReference('tk2Name').show();
					me.lookupReference('tk2Column').show();
				} else {
					me.lookupReference('tk2Name').hide();
					me.lookupReference('tk2Column').hide();
				}
				if(trackingKeyRecord.tk3Allow == 1) {
					if(trackingKeyRecord.tk3Req != null && trackingKeyRecord.tk3Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk3Name)) {
						me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk3Name').allowBlank = false;
					} else {
						me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
					}
					me.lookupReference('tk3Column').setText(trackingKeyRecord.tk3Name);
					me.lookupReference('tk3Name').show(); 
					me.lookupReference('tk3Column').show();
				} else {
					me.lookupReference('tk3Name').hide();
					me.lookupReference('tk3Column').hide();
				}
				if(trackingKeyRecord.tk4Allow == 1) {
					if(trackingKeyRecord.tk4Req != null && trackingKeyRecord.tk4Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk4Name)) {
						me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk4Name').allowBlank = false;
					} else {
						me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
					}
					me.lookupReference('tk4Column').setText(trackingKeyRecord.tk4Name);
					me.lookupReference('tk4Name').show();
					me.lookupReference('tk4Column').show();
				} else {
					me.lookupReference('tk4Name').hide();
					me.lookupReference('tk4Column').hide();
				}
				if(trackingKeyRecord.tk5Allow == 1) {
					if(trackingKeyRecord.tk5Req != null && trackingKeyRecord.tk5Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk5Name)) {
						me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk5Name').allowBlank = false;
					} else {
						me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
					}
					me.lookupReference('tk5Column').setText(trackingKeyRecord.tk5Name);
					me.lookupReference('tk5Name').show();
					me.lookupReference('tk5Column').show();
				} else {
					me.lookupReference('tk5Name').hide();
					me.lookupReference('tk5Column').hide();
				}
				if(trackingKeyRecord.tk6Allow == 1) {
					if(trackingKeyRecord.tk6Req != null && trackingKeyRecord.tk6Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk6Name)) {
						me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk6Name').allowBlank = false;
					} else {
						me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
					}
					me.lookupReference('tk6Column').setText(trackingKeyRecord.tk6Name);
					me.lookupReference('tk6Name').show();
					me.lookupReference('tk6Column').show();
				} else {
					me.lookupReference('tk6Name').hide();
					me.lookupReference('tk6Column').hide();
				}
				if(trackingKeyRecord.tk7Allow == 1) {
					if(trackingKeyRecord.tk7Req != null && trackingKeyRecord.tk7Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk7Name)) {
						me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk7Name').allowBlank = false;
					} else {
						me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
					}
					me.lookupReference('tk7Column').setText(trackingKeyRecord.tk7Name);
					me.lookupReference('tk7Name').show();
					me.lookupReference('tk7Column').show();
				} else {
					me.lookupReference('tk7Name').hide();
					me.lookupReference('tk7Column').hide();
				}
				if(trackingKeyRecord.tk8Allow == 1) {
					if(trackingKeyRecord.tk8Req != null && trackingKeyRecord.tk8Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk8Name)) {
						me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk8Name').allowBlank = false;
					} else {
						me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
					}
					me.lookupReference('tk8Column').setText(trackingKeyRecord.tk8Name);
					me.lookupReference('tk8Name').show();
					me.lookupReference('tk8Column').show();
				} else {
					me.lookupReference('tk8Name').hide();
					me.lookupReference('tk8Column').hide();
				}
				if(trackingKeyRecord.tk9Allow == 1) {
					if(trackingKeyRecord.tk9Req != null && trackingKeyRecord.tk9Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk9Name)) {
						me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk9Name').allowBlank = false;
					} else {
						me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
					}
					me.lookupReference('tk9Column').setText(trackingKeyRecord.tk9Name);
					me.lookupReference('tk9Name').show();
					me.lookupReference('tk9Column').show();
				} else {
					me.lookupReference('tk9Name').hide();
					me.lookupReference('tk9Column').hide();
				}
				if(trackingKeyRecord.tk10Allow == 1) {
					if(trackingKeyRecord.tk10Req != null && trackingKeyRecord.tk10Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk10Name)) {
						me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name +  "<span class='required-cls'>*</span>");
						me.lookupReference('tk10Name').allowBlank = false;
					} else {
						me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
					}
					me.lookupReference('tk10Column').setText(trackingKeyRecord.tk10Name);
					me.lookupReference('tk10Name').show();
					me.lookupReference('tk10Column').show();
				} else {
					me.lookupReference('tk10Name').hide();
					me.lookupReference('tk10Column').hide();
				}
			} else {
				if(me.lookupReference('trackingKeysFieldSet')){
					me.lookupReference('trackingKeysFieldSet').hide();
				}
			}
			
		}
	}*/
	
});