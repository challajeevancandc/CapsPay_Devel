Ext.define('CapsPay.view.adminview.rules.otrules.OtRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-otrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.model.rules.OtRuleDetail', 'CapsPay.model.rules.OtRuleDetailMultiplier'],
	formFieldValues : '',
	otRuleId : null,
	currentEffectiveDate : null,
	
	init: function(view) {
		console.log('init-otrule');
		this.createInitialDetailRecord();
	},
	
	createInitialDetailRecord: function() {
		var controller = this,
			me = controller.getView();
		
		me.nextMultiplier = 8;
		var multiplierCount = me.nextMultiplier;
		var dayCodes = ['5', '6', '7', 'H'];
		var otRuleHeaderForm = me.lookupReference('otRuleHeaderForm');
		var otMultiplierForm = me.lookupReference('otMultiplierForm');
		// Create First row of Multiplier Form
		var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
		otRuleDetailModel.set('otRuleDetailId', 0);
		//otRuleDetailId
		//ruleMultiplierDetailId
		otMultiplierForm.loadRecord(otRuleDetailModel);
		var detailRecords = [];
		for (var i = 0; i < dayCodes.length; i++) {
			var dayCode = dayCodes[i];
			
			var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
			var multipliers = [];
			for (var j = 0; j < multiplierCount; j++) {
				var multiplierDetail = Ext.create('CapsPay.model.rules.OtRuleDetailMultiplier');
				multiplierDetail.set('ruleMultiplierDetailId', 0);
				multiplierDetail.set('ruleSortIndex', j + 1);
				multipliers.push(multiplierDetail.data);
			}
			otRuleDetailModel.set('otRuleMultiplierDetailList', multipliers);
						
			otRuleDetailModel.set('dayCode', dayCode);
			otRuleDetailModel.set('otRuleDetailId', 0);
			var dayCodeFormId = 'dayCode' + dayCode + 'Form';
			var dayCodeForm = me.lookupReference(dayCodeFormId);
						
			dayCodeForm.loadRecord(otRuleDetailModel);
			detailRecords.push(otRuleDetailModel.data);
			controller.toggleOtMultipliers(multiplierCount, dayCodeForm, otMultiplierForm);			
		}
		
		otRuleHeaderForm.detailRecord = detailRecords;
	},
	
	onEffectiveDateSelect : function(combo, record, eOpts) {
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchOtRuleHeaderDetail(this.otRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate');
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store otRuleId
			me.otRuleId = selectedRecord.get('otRuleId');
			//Getting the current form object
			me.currentForm = this.lookupReference('otRulesForm');
			// load record in form
			me.currentForm.reset();
			console.log('selectedRecord', selectedRecord);
			me.currentForm.loadRecord(selectedRecord);
			// TODO: Build a custom load method.
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(this.currentForm);
			me.nextMultiplier = 8; // Reset it to 8
			//Load effective dated rows combo store
			var otRuleEffectiveDateComboStore = me.getStore('otRuleEffectiveDateComboList');
			otRuleEffectiveDateComboStore.getProxy().setExtraParams({
				otRuleId : selectedRecord.get('otRuleId')
			});
			otRuleEffectiveDateComboStore.load(function(records,operation,success) {
				if (success) {
					if (records.length > 0) {
						//load ot rule header detail
						me.fetchOtRuleHeaderDetail(selectedRecord.get('otRuleId'), null);
					}
					
				}
			});
		
		}
	},
	
	fetchOtRuleHeaderDetail : function(otRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate ==  null) {
			 paramsObject = {
					 'otRuleId' : otRuleId
					};
		} else {
			 paramsObject =	{
				 'otRuleId' : otRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var otRuleHeaderDetailStore = Helper.getStoreObject('otRulesController/getOtRuleHeaderDetails','CapsPay.model.rules.OtRule',paramsObject,false);
		
		otRuleHeaderDetailStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					//ot rule header data
					var otRuleHeaderData = records[0];
					var effectiveDate = new Date();
					if (otRuleHeaderData.get('effectiveDate')) {
						effectiveDate = otRuleHeaderData.get('effectiveDate');
						me.currentEffectiveDate = effectiveDate;
					}
					var otRuleHeaderForm = me.lookupReference('otRuleHeaderForm');
					otRuleHeaderForm.loadRecord(otRuleHeaderData);
					me.lookupReference('effectiveDate').setValue(effectiveDate);
					
					//ot rule header detail data
					var otRuleHeaderDetailData = records[0].get('otRuleHeaderDetailDtoList');
					
					otRuleHeaderForm.detailRecord = otRuleHeaderDetailData;
					//populate the header detail
					console.log(otRuleHeaderDetailData);
					var otMultiplierForm = me.lookupReference('otMultiplierForm');
					
					var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
					Ext.apply(otRuleDetailModel.data, otRuleHeaderDetailData[0]);
					otMultiplierForm.loadRecord(otRuleDetailModel);
					
					if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
						var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
						var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
						if (index > -1) {
							me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
						}
					}
					var multiplierCount = 0;
					if (otRuleDetailModel.get('otRuleMultiplierDetailList') && otRuleDetailModel.get('otRuleMultiplierDetailList').length > 0) {
						otRuleDetailModel.get('otRuleMultiplierDetailList').forEach(function(rec) {
							if (rec.ruleSortIndex >= 4) {
								var multiplierFieldId = 'r' + rec.ruleSortIndex + 'Multiplier';							
								var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
								if (rMultiplier) rMultiplier.setValue(rec.ruleMultiplier);
							}
							multiplierCount++;
						});
						me.nextMultiplier = multiplierCount;
					}
					
					console.log('Multipliers Used:', multiplierCount);
					for (var i = 0; i < otRuleHeaderDetailData.length; i++) {
						var otRuleDetailModel = Ext.create('CapsPay.model.rules.OtRuleDetail');
						Ext.apply(otRuleDetailModel.data, otRuleHeaderDetailData[i]);
						var dayCode = otRuleDetailModel.get('dayCode');
						var dayCodeFormId = 'dayCode' + dayCode + 'Form';
						var dayCodeForm = me.lookupReference(dayCodeFormId);
						//console.log(otRuleDetailModel);
						dayCodeForm.loadRecord(otRuleDetailModel);
						
						me.toggleOtMultipliers(multiplierCount, dayCodeForm, otMultiplierForm);
						
						otRuleDetailModel.get('otRuleMultiplierDetailList').forEach(function(rec) {
							if (rec) {
								var hourFieldId = 'r' + rec.ruleSortIndex + 'Hours',
								hourField = dayCodeForm.getForm().findField(hourFieldId);							
								if (hourField)
									hourField.setValue(rec.ruleHours);	
							}			
						});
					}
					//me.toggleOtMultiplierColumn(13);
				}
			}
		});
		
	},
	
	toggleOtMultipliers: function(multiplierCount, dayCodeForm, otMultiplierForm) {		
		//if (multiplierCount > 8) {
			//var otMultiplierForm = me.lookupReference('otMultiplierForm');
			for (var i = 9; i <= 13; i++) {
				var isShow = i <= multiplierCount ? true : false;
				var multiplierFieldId = 'r' + i + 'Multiplier';							
				var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
				if (rMultiplier) rMultiplier.setVisible(isShow);
				
				var hourFieldId = 'r' + i + 'Hours',
				hourField = dayCodeForm.getForm().findField(hourFieldId);							
				if (hourField) {
					hourField.setVisible(isShow);
				}
			}
		//} else 
	},
	
	toggleOtMultiplierColumn: function(index) {
		if (r < 8 && r > 13) return;		
		//if (me) {
		var otMultiplierForm = this.lookupReference('otMultiplierForm');
		for (var r = 8; r <= index; r++) {			
			var multiplierFieldId = 'r' + r + 'Multiplier';
			var hourFieldId = 'r' + r + 'Hours';
			
			if (otMultiplierForm) {
				var rMultiplier = otMultiplierForm.getForm().findField(multiplierFieldId);
				if (rMultiplier) rMultiplier.setVisible(true);
			}	
			var dayCodes = ['5', '6', '7', 'H']
			
			for (var i = 0; i< dayCodes.length; i++) {
				var dayCodeFormId = 'dayCode' + dayCodes[i] + 'Form';
				var dayCodeForm = this.lookupReference(dayCodeFormId);
				
				if (dayCodeForm) {
					hourField = dayCodeForm.getForm().findField(hourFieldId);							
					if (hourField) {
						hourField.setVisible(true);
					}
				}
			}	
		}
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		this.formFieldValues = this.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = this.lookupReference('effectiveDateList').getStore();
		if (me.lookupReference('otRulesForm').isValid() && me.isValidContent()) {
		if (this.formFieldValues.otRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
			if (this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()) {
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
				if (recordIndex > -1) {
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
				} else { // create new effective date
					//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
					me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.otRuleId);
				}
			} else { // update record
				me.save(me);
			}
		}
		else { //new record 
			me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.otRuleId);
		}
		}
			
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, otRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(otRuleId != '' && otRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(otRuleId != '' && otRuleId != undefined){
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues , isNewRecordWithSameOtRuleId) {
			var otRuleHeaderDetailDtoList = formValues.otRuleHeaderDto.otRuleHeaderDetailDtoList;
			for (var i = 0 ; i < otRuleHeaderDetailDtoList.length ; i++) {
				otRuleHeaderDetailDtoList[i].otRuleDetailId = null;
				if(isNewRecordWithSameOtRuleId) {
					otRuleHeaderDetailDtoList[i].otRuleHeaderId = null;
					formValues.otRuleHeaderDto.otRuleHeaderId = null;
				}
			}
			return formValues;
	},
	
	save : function(me) {
		var me = this;
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (me.formFieldValues.otRuleId != null && me.formFieldValues.otRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onRefreshBtnClick : function(btn) {
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.reloadGrid(this.lookupReference('otRulesGrid'), this.lookupReference('otRulesForm'));
	},
	
	prepareRequestObject : function() {
		this.currentForm = this.lookupReference('otRulesForm');
		this.currentGrid = this.lookupReference('otRulesGrid');
		var otRuleDetail = this.lookupReference('otRuleDetail').getValues();
		otRuleDetail.isActive = this.lookupReference('isActive').getValue() ? 1 : 0;
		otRuleDetail.isStandardRule = this.lookupReference('isStandardRule').getValue() ? 1 : 0;
		var otRuleHeader = this.lookupReference('otRuleHeaderForm').getValues();
		if (this.lookupReference('longDayRuleCombo').getValue() != null) {
			otRuleHeader.otRuleLongDayId = this.lookupReference('longDayRuleCombo').getValue();
		}
		else {
			otRuleHeader.otRuleLongDayId = null;
		}
		var otMultiplierDetail = this.lookupReference('otMultiplierForm').getValues();
		
		var otRuleHeaderDetailDtoList = this.processDetailGridObject(otMultiplierDetail);
		otRuleHeader.otRuleHeaderDetailDtoList = otRuleHeaderDetailDtoList;
		otRuleDetail.otRuleHeaderDto = otRuleHeader;
		this.formFieldValues = otRuleDetail;
		return this.formFieldValues;
	},
	
	processDetailGridObject: function(otMultiplierDetail) {
		var otRuleHeaderForm = this.lookupReference('otRuleHeaderForm');
		var otMultiplierDetailForm = this.lookupReference('otMultiplierForm').getForm();
		//var otMultiplierDetail = this.lookupReference('otMultiplierForm');
			
		var otRuleDetails = otRuleHeaderForm.detailRecord;
		
		if (otMultiplierDetail && otRuleDetails) {
			//headerDetailObj.otRuleMultiplierDetailList = [];
			
			// Check if there are more than 8 records
			var maxCnt = !Ext.isEmpty(otMultiplierDetail.r13Multiplier) && otMultiplierDetail.r13Multiplier > 0  ? 13 : 
							!Ext.isEmpty(otMultiplierDetail.r12Multiplier) && otMultiplierDetail.r12Multiplier > 0  ? 12 : 
								!Ext.isEmpty(otMultiplierDetail.r11Multiplier) && otMultiplierDetail.r11Multiplier > 0 ? 11 :
									!Ext.isEmpty(otMultiplierDetail.r10Multiplier) && otMultiplierDetail.r10Multiplier > 0 ? 10 :
										!Ext.isEmpty(otMultiplierDetail.r9Multiplier) && otMultiplierDetail.r9Multiplier > 0 ? 9 : 8;
			
			
			for (var i = 0; i < otRuleDetails.length; i++) {
				
				var ruleDetail = otRuleDetails[i].data ? otRuleDetails[i].data : otRuleDetails[i];
				var dayCodeFormId = 'dayCode' + ruleDetail.dayCode + 'Form';
				var dayCodeForm = this.lookupReference(dayCodeFormId);
				var dayCodeFormData = dayCodeForm.getValues();
				
				var multiplierList = ruleDetail.otRuleMultiplierDetailList;
				
				for (var m = 0; m < multiplierList.length; m++) {
					var multiplierObj = multiplierList[m].data ? multiplierList[m].data : multiplierList[m];
					var idx = m + 1;
					var rMultiplierId = 'r' + idx + 'Multiplier';
					var rMultiplier = otMultiplierDetailForm.findField(rMultiplierId);
					
					var rHoursId = 'r' + idx + 'Hours';
					var rHours = dayCodeForm.getForm().findField(rHoursId);
					
					multiplierObj.ruleMultiplier = rMultiplier && rMultiplier.getValue() ? rMultiplier.getValue() : multiplierObj.ruleMultiplier;
					multiplierObj.ruleHours = rHours && rHours.getValue() ? rHours.getValue() : multiplierObj.ruleHours;					
				}
				
				// Add new multipliers
				if (maxCnt > multiplierList.length) {
					var newMultiplierCount = maxCnt - multiplierList.length;
					
					for (var cnt = multiplierList.length + 1; cnt <= maxCnt; cnt++) {
						var rMultiplierId = 'r' + cnt + 'Multiplier';
						var rMultiplier = otMultiplierDetailForm.findField(rMultiplierId);
					
						var rHoursId = 'r' + cnt + 'Hours';
						var rHours = dayCodeForm.getForm().findField(rHoursId);
						
						var newMultiplier = {
							//otRuleDetailId: ruleDetail.otRuleDetailId,
							ruleMultiplierDetailId: 0,
							ruleMultiplier: rMultiplier.getValue(),
							ruleHours: rHours.getValue(),
							ruleSortIndex: cnt							
						}
						
						multiplierList.push(newMultiplier);
					}
				}
			}		
		}
		
		return otRuleDetails;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		//get the form values
		var copyRuleName = this.lookupReference('ruleNameField').getValue()+ " - Copy";
		this.formFieldValues.ruleName = copyRuleName;
		this.formFieldValues.otRuleId = null;
		this.formFieldValues.otRuleHeaderDto.otRuleHeaderId = null;
		this.formFieldValues.otRuleHeaderDto.otRuleId = null;
		var otRuleDetailDtoList = this.formFieldValues.otRuleHeaderDto.otRuleHeaderDetailDtoList;
		//if (me.otRuleDetailId != null) {
			for (var i = 0 ; i < otRuleDetailDtoList.length ; i++) {
				otRuleDetailDtoList[i].otRuleDetailId = null;
				otRuleDetailDtoList[i].otRuleHeaderId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm',Helper.COPY_OPERATION,
				this.lookupReference('otRulesGrid'),this.lookupReference('otRulesForm').getForm(), me.formFieldValues);
	},
	
	//Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid,	currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg	: 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					//submiting the record
					me.submitFormDetails(operation, currentGrid, currentForm, formFieldValues, isGridListRefresh);
					// clear the effective date combo
					me.lookupReference('effectiveDateList').getStore().removeAll();
				} else {
					return;
				}
			}

		});
	},
	
		
	onClearBtnClick : function() {
		this.formFieldValues = '';
		this.otRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('otRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('otRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('otRulesForm').reset();
		
		this.createInitialDetailRecord();
	},
	
		
	isValidContent : function() {
		if (parseFloat(this.lookupReference('weekOtAfterField').getValue()) < 24) {
			Helper.showMessage('Error','Weekly total hours must be greater than 24',null,Ext.MessageBox.ERROR);
			this.lookupReference('weekOtAfterField').focus();
			return false;
		}
		if ((parseFloat(this.lookupReference('default100xField').getValue()) > 0)
		|| (parseFloat(this.lookupReference('default150xField').getValue()) > 0	)
		|| (parseFloat(this.lookupReference('default200xField').getValue()) > 0	)
		) {
			if ((parseFloat(this.lookupReference('default100xField').getValue()) != 99)
			&& (parseFloat(this.lookupReference('default150xField').getValue()) != 99)
			&& (parseFloat(this.lookupReference('default200xField').getValue()) != 99)
			) {
				Helper.showMessage('Error','If Defaults specified, one entry must have 99',null,Ext.MessageBox.ERROR);
				this.lookupReference('default100xField').focus();
				return false;
			}
		}
		else {
			if (parseFloat(this.lookupReference('r1Multiplier').getValue()) == 0) {
				Helper.showMessage('Error','When Day 1-5 1X Value is Zero, Defaults must be entered.',null,Ext.MessageBox.ERROR);
				this.lookupReference('default100xField').focus();
				return false;
			}
		}
		
		return true;
	}
	
	
});
