/**
 * Admin's rules - Rest Violation Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-restviolationrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],

	requires : ['CapsPay.model.rules.RestViolationRuleDetail'],
	formFieldValues : '',
	restViolationRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts) {
		var me = this;
		Helper.showProgressWin('Loading...','Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchRestViolationRuleDetail(me.restViolationRuleId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate');//Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store restViolationRuleId
			me.restViolationRuleId = selectedRecord.get('restViolationRuleId');
			//Getting the current form object
			me.currentForm = me.lookupReference('restViolationRulesForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			
			//Load effective dated rows combo store
			var restViolationRuleEfectiveDateComboStore = me.getStore('restViolationRuleEffectiveDateComboList');
			restViolationRuleEfectiveDateComboStore.getProxy().setExtraParams({
				restViolationRuleId : selectedRecord.get('restViolationRuleId')
			});
			restViolationRuleEfectiveDateComboStore.load(function(records,operation,success) {
				if (success) {
					if (records.length > 0) {
						//load rest violation rule detail
						me.fetchRestViolationRuleDetail(selectedRecord.get('restViolationRuleId'), null);
					} else {
						Ext.MessageBox.hide();
					}
				}
			});
		}
	},
	
	fetchRestViolationRuleDetail : function(restViolationRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate ==  null) {
			 paramsObject = {
					 'restViolationRuleId' : restViolationRuleId
					};
		} else {
			 paramsObject =	{
				 'restViolationRuleId' : restViolationRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var restViolationRuleDetailStore = Helper.getStoreObject('restViolationRuleController/getRestViolationRuleDetails','CapsPay.model.rules.RestViolationRuleDetail',paramsObject,false);
		restViolationRuleDetailStore.load(function(records, operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if (operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					//change of day detail data
					var restViolationRuleDetailData = records;
					if (restViolationRuleDetailData) {
						var effectiveDate = new Date();
						//populate the change of day detail  
						for(var i = 0; i < restViolationRuleDetailData.length; i++) {
							var restViolationRuleDetailModel = Ext.create('CapsPay.model.rules.RestViolationRuleDetail');
							Ext.apply(restViolationRuleDetailModel.data,restViolationRuleDetailData[i].data);
							if (restViolationRuleDetailModel.get('effectiveDate')) {
								effectiveDate = restViolationRuleDetailModel.get('effectiveDate'); //Ext.util.Format.date(new Date(restViolationRuleDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('restViolationRuleDetailForm').loadRecord(restViolationRuleDetailModel);
							me.lookupReference('effectiveDate').setValue(effectiveDate);
							if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
						}
					}
				}
			}
		});
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.formFieldValues = me.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		if (me.lookupReference('restViolationRulesForm').isValid() && me.isValidContent()) {
		if (me.formFieldValues.restViolationRuleId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
			if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
				if (recordIndex > -1) {
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
				} else { // create new effective date
					me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.restViolationRuleId);
					
				}
			} else { // update record
				me.save(me);
			}
		}
		else{ //new record
			me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.restViolationRuleId);
		}
	}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, restViolationRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if (restViolationRuleId != '' && restViolationRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (restViolationRuleId != '' && restViolationRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	
	updateDetailId : function(formValues , isNewRecordUnderSameRestViolationRuleId) {
		if (isNewRecordUnderSameRestViolationRuleId) {
			var restViolationRuleDetailDtoList = formValues.restViolationRuleDetailDtoList;
			for(var i = 0 ; i < restViolationRuleDetailDtoList.length ; i++) {
				restViolationRuleDetailDtoList[i].restViolationRuleDetailId = null;
			} 
		}
		return formValues;
	},
	
	prepareRequestObject : function() {
		var me = this;	
		me.currentForm = me.lookupReference('restViolationRulesForm');
		me.currentGrid = me.lookupReference('restViolationRulesGrid');
		var restViolationRule = me.lookupReference('restViolationRuleForm').getValues();
		var restViolationRuleDetails = me.lookupReference('restViolationRuleDetailForm').getValues();
		var effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		restViolationRuleDetails.effectiveDate = effectiveDate;
		var restViolationDetails = [];
		restViolationDetails.push(restViolationRuleDetails);
		restViolationRule.restViolationRuleDetailDtoList = restViolationDetails;
		me.formFieldValues = restViolationRule;
		return me.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		me.formFieldValues = me.prepareRequestObject();
		//get the form values
		var copyRuleName = me.lookupReference('ruleNameField').getValue();
		if (copyRuleName.length > 40) {
			copyRuleName = copyRuleName.substring(0, 38)+ " - Copy";
		} else {
			copyRuleName = copyRuleName+ " - Copy";
		}
		me.formFieldValues.ruleName = copyRuleName;
		me.formFieldValues.restViolationRuleId = null;
		var restViolationRuleDetailDtoList = me.formFieldValues.restViolationRuleDetailDtoList;
		//if (me.restViolationRuleDetailId != null) {
			for(var i = 0 ; i < restViolationRuleDetailDtoList.length ; i++) {
				restViolationRuleDetailDtoList[i].restViolationRuleId = null;
				restViolationRuleDetailDtoList[i].restViolationRuleDetailId = null;
			} 
		//}
		// code to copy record
			if (me.lookupReference('restViolationRulesForm').isValid() && me.isValidContent()) {
			me.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm',Helper.COPY_OPERATION,
					me.lookupReference('restViolationRulesGrid'),me.lookupReference('restViolationRulesForm').getForm(), me.formFieldValues);
			}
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
	
	save : function(me) {
		//var me = this;
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (me.formFieldValues.restViolationRuleId != null && me.formFieldValues.restViolationRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective date combo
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
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
									me.lookupReference('flat1').disable();
									me.lookupReference('flat2').disable();
									me.lookupReference('flat3').disable();
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									// me.lookupReference(me.getView().gridReference).reload();
								}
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
		var me= this;
		me.formFieldValues = '';
		me.restViolationRuleId = null;
		me.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('restViolationRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('restViolationRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('restViolationRulesForm').reset();
		me.lookupReference('flat1').disable();
		me.lookupReference('flat2').disable();
		me.lookupReference('flat3').disable();
	},
	
	onRefreshBtnClick : function(btn) {
		var me= this;
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.reloadGrid(me.lookupReference('restViolationRulesGrid'), me.lookupReference('restViolationRulesForm'));
		me.lookupReference('flat1').disable();
		me.lookupReference('flat2').disable();
		me.lookupReference('flat3').disable();
	},
	
	onPenalityPaymentSelect1 : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('flat1').enable();
			} 
			else {
				me.lookupReference('flat1').reset();
				me.lookupReference('flat1').disable();
			}
		}
	},
	onPenalityPaymentSelect2 : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('flat2').enable();
			} 
			else {
				me.lookupReference('flat2').reset();
				me.lookupReference('flat2').disable();
			}
		}
	},
	onPenalityPaymentSelect3 : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('flat3').enable();
			} 
			else {
				me.lookupReference('flat3').reset();
				me.lookupReference('flat3').disable();
			}
		}
	},

	isValidContent : function() {
		var me = this;
		//weekly duration
		var txtWeekly5DayDurationBand1 = (me.lookupReference('txtWeekly5DayDurationBand1').getValue() == null) ? 0 : me.lookupReference('txtWeekly5DayDurationBand1').getValue();
		var txtWeekly5DayDurationBand2 = (me.lookupReference('txtWeekly5DayDurationBand2').getValue() == null) ? 0 : me.lookupReference('txtWeekly5DayDurationBand2').getValue();
		var txtWeekly6DayDuration = (me.lookupReference('txtWeekly6DayDuration').getValue() == null) ? 0 : me.lookupReference('txtWeekly6DayDuration').getValue();
		var txtWeekly7DayDuration = (me.lookupReference('txtWeekly7DayDuration').getValue() == null) ? 0 : me.lookupReference('txtWeekly7DayDuration').getValue();
		var txtWeeklyDay1StartTime = me.lookupReference('txtWeeklyDay1StartTime').getValue();
		
		//weekly payment
		var cmbWeekly5DayPaymentBand1 = me.lookupReference('cmbWeekly5DayPaymentBand1');
		var cmbWeekly5DayPaymentBand2 = me.lookupReference('cmbWeekly5DayPaymentBand2');
		var cmbWeekly6DayPayment = me.lookupReference('cmbWeekly6DayPayment');
		var cmbWeekly7DayPayment = me.lookupReference('cmbWeekly7DayPayment');
		//Length/Rest period
		var txtWeekly5DayWeekendLengthBand1 = me.lookupReference('txtWeekly5Day1RestPeriod').getValue();
		var txtWeekly5DayWeekendLengthBand2 = me.lookupReference('txtWeekly5Day2RestPeriod').getValue();
		var txtWeekly6DayWeekendLength = me.lookupReference('txtWeekly6DayRestPeriod').getValue();
		var txtWeekly7DayWeekendLength = me.lookupReference('txtWeekly7DayRestPeriod').getValue();
		//daily band
		var dailyBand1 = me.lookupReference('dailyBand1').getValue();
		var dailyBand2 = me.lookupReference('dailyBand2').getValue();
		var dailyBand3 = me.lookupReference('dailyBand3').getValue();
		// daily band duration
		var cmbRule1DurationDaily = me.lookupReference('cmbRule1DurationDaily');
		var cmbRule3DurationDaily = me.lookupReference('cmbRule3DurationDaily');
		// daily penalty pmt
		var cmbRule1PaymentDaily = me.lookupReference('cmbRule1PaymentDaily');
		var cmbRule2PaymentDaily = me.lookupReference('cmbRule2PaymentDaily');
		var cmbRule3PaymentDaily = me.lookupReference('cmbRule3PaymentDaily');
		if ((me.lookupReference('portalToPortalCheckBox').getValue()) &&
		((me.lookupReference('includeTravelAmCheckBox').getValue())||(me.lookupReference('includeTravelPmCheckBox').getValue())
				||(me.lookupReference('includeMakeupAmCheckBox').getValue())||(me.lookupReference('includeMakeupAmCheckBox').getValue()))		
		) {
			Helper.showMessage('Error','You cannot mix Portal To Portal with any of the Include options',null,Ext.MessageBox.ERROR);
			return false;
		}
		
				
		if ((parseFloat(dailyBand1) > 0) && (((cmbRule1DurationDaily.getRawValue() == '') || (cmbRule1DurationDaily.getRawValue().trim().length <= 0) && ((cmbRule1PaymentDaily.getRawValue().trim() != '')&&(cmbRule1PaymentDaily.getRawValue().trim().length > 0)) )
				|| ((cmbRule1DurationDaily.getRawValue().trim() != '') && (cmbRule1DurationDaily.getRawValue().trim().length > 0) && ((cmbRule1PaymentDaily.getRawValue().trim() == '') || (cmbRule1PaymentDaily.getRawValue().trim().length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 1 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}
		
				
		if ((parseFloat(dailyBand2) > 0) && (((cmbRule1DurationDaily.getRawValue().trim() == '') || (cmbRule1DurationDaily.getRawValue().length <= 0) && ((cmbRule2PaymentDaily.getRawValue().trim() != '')&&(cmbRule2PaymentDaily.getRawValue().trim().length > 0)) )
				|| ((cmbRule1DurationDaily.getRawValue().trim() != '') && (cmbRule1DurationDaily.getRawValue().trim().length > 0) && ((cmbRule2PaymentDaily.getRawValue().trim() == '') || (cmbRule2PaymentDaily.getRawValue().trim().length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 2 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}
		
		if ((parseFloat(dailyBand3) > 0) && (((cmbRule3DurationDaily.getRawValue().trim() == '') || (cmbRule3DurationDaily.getRawValue().trim().length <= 0) && ((cmbRule3PaymentDaily.getRawValue().trim() != '')&&(cmbRule3PaymentDaily.getRawValue().trim().length > 0)) )
				|| ((cmbRule3DurationDaily.getRawValue().trim() != '') && (cmbRule3DurationDaily.getRawValue().trim().length > 0) && ((cmbRule3PaymentDaily.getRawValue().trim() == '') || (cmbRule3PaymentDaily.getRawValue().trim().length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 3 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}
		
		if ((parseFloat(dailyBand2) > 0) && (parseFloat(dailyBand2) >= parseFloat(dailyBand1))) {
			Helper.showMessage('Error','If entered, Daily Band 2 Period Hours must be less than Daily Band 1 Period Hours',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(dailyBand3) > 0) && ((parseFloat(dailyBand3) >= parseFloat(dailyBand1))
		||	(parseFloat(dailyBand3) >= parseFloat(dailyBand2))	
		)) {
			Helper.showMessage('Error','If entered, Daily Band 3 Period Hours must be less than Daily Band 1 and 2 Period Hours',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(txtWeekly5DayDurationBand1) > 0) && ((cmbWeekly5DayPaymentBand1.getValue() == null) || (cmbWeekly5DayPaymentBand1.getRawValue().trim().length <= 0) 
			|| (txtWeekly5DayWeekendLengthBand1 == null) || (txtWeekly5DayWeekendLengthBand1.toString().length <= 0))) {
			
			Helper.showMessage('Error','If Weekly 5-Day Band 1 Period Hours are entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(txtWeekly5DayDurationBand2) > 0) && ((parseFloat(txtWeekly5DayDurationBand1) == 0) || (txtWeekly5DayDurationBand1 == null))) {
			Helper.showMessage('Error','If Weekly 5-Day Band 2 fields entered then the Weekly 5-Day Band 1 fields must also be entered',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(txtWeekly5DayDurationBand2) > 0) && ((cmbWeekly5DayPaymentBand2.getValue() == null) 	
				|| (cmbWeekly5DayPaymentBand2.getRawValue().trim().length <= 0) 
				|| (txtWeekly5DayWeekendLengthBand2 == null) 
				|| (txtWeekly5DayWeekendLengthBand2.toString().length <= 0) )) {
			Helper.showMessage('Error','If Weekly 5-Day Band 2 Period Hours are entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(txtWeekly6DayDuration) > 0) && ((cmbWeekly6DayPayment.getValue() == null) 
				|| (cmbWeekly6DayPayment.getRawValue().trim().length <= 0) 
				|| (txtWeekly6DayWeekendLength == null) 
				|| (txtWeekly6DayWeekendLength.toString().length <= 0) )) {
			Helper.showMessage('Error','If Weekly 6-Day Duration is entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(txtWeekly7DayDuration) > 0) && ((cmbWeekly7DayPayment.getValue() == null) 
				|| (cmbWeekly7DayPayment.getRawValue().trim().length <= 0) 
				|| (txtWeekly7DayWeekendLength == null) 
				|| (txtWeekly7DayWeekendLength.toString().length <= 0) )) {
			Helper.showMessage('Error','If Weekly 7-Day Duration is entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		/*
		if ((parseFloat(txtWeekly5DayDurationBand2) > 0) && (parseFloat(txtWeeklyDay1StartTime) == 0)) {
			Helper.showMessage('Error','If Weekly 5-Day Band 2 Period Hours are entered then Weekly Day 1 Start Time must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if ((parseFloat(txtWeeklyDay1StartTime) > 0) && (parseFloat(txtWeekly5DayDurationBand2) == 0)) {
			Helper.showMessage('Error','If Weekly Day 1 Start Time is entered then Weekly 5-Day Band 2 fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		*/
		
		if(me.lookupReference('isInterval1').getValue()==1 && me.lookupReference('interval1').getValue()==0){
			Helper.showMessage('Error','Interval of Daily Band 1 is required',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if(me.lookupReference('isInterval2').getValue()==1 && me.lookupReference('interval2').getValue()==0){
			Helper.showMessage('Error','Interval of Daily Band 2 is required',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if(me.lookupReference('isInterval3').getValue()==1 && me.lookupReference('interval3').getValue()==0){
			Helper.showMessage('Error','Interval of Daily Band 3 is required',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		return true;
	},
	
	onPaymentChange1 : function(field, newValue, oldValue){

		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('weeklyflat1').enable();
			} 
			else {
				me.lookupReference('weeklyflat1').reset();
				me.lookupReference('weeklyflat1').disable();
			}
		}

	},
	onPaymentChange2 : function(field, newValue, oldValue){

		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('weeklyflat2').enable();
			} 
			else {
				me.lookupReference('weeklyflat2').reset();
				me.lookupReference('weeklyflat2').disable();
			}
		}

	},
	onPaymentChange3 : function(field, newValue, oldValue){

		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('weeklyflat3').enable();
			} 
			else {
				me.lookupReference('weeklyflat3').reset();
				me.lookupReference('weeklyflat3').disable();
			}
		}

	},
	onPaymentChange4 : function(field, newValue, oldValue){

		var me = this;
		if (field.getSelectedRecord()) {
			//me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var flat = field.getSelectedRecord().get('penalty');
			if (flat == "flat") {
				me.lookupReference('weeklyflat4').enable();
			} 
			else {
				me.lookupReference('weeklyflat4').reset();
				me.lookupReference('weeklyflat4').disable();
			}
		}

	},
	
	onMultipleIntervalCheck : function(){
		var me = this;
		if(me.lookupReference('isInterval1').getValue()==1){
			me.lookupReference('interval1').enable();
		}else{
			me.lookupReference('interval1').disable();
			me.lookupReference('interval1').setValue(0);
		}
		if(me.lookupReference('isInterval2').getValue()==1){
			me.lookupReference('interval2').enable();
		}else {
			me.lookupReference('interval2').disable();
			me.lookupReference('interval2').setValue(0);
		}
		if(me.lookupReference('isInterval3').getValue()==1){
			me.lookupReference('interval3').enable();
		}else {
			me.lookupReference('interval3').disable();
			me.lookupReference('interval3').setValue(0);
		}
	},
	
	
	
	onPenaltyDurSelect : function(){
		var me = this;
		if(me.lookupReference('cmbRule1DurationDaily').getValue()!=null
			&& me.lookupReference('cmbRule1DurationDaily').getValue().startsWith('REST')){
			me.lookupReference('restPeriod1').enable();
		}else{
			me.lookupReference('restPeriod1').disable();
			me.lookupReference('restPeriod1').setValue(0);
		}
		if(me.lookupReference('cmbRule2DurationDaily').getValue()!=null
			&& me.lookupReference('cmbRule2DurationDaily').getValue().startsWith('REST')){
			me.lookupReference('restPeriod2').enable();
		}else{
			me.lookupReference('restPeriod2').disable();
			me.lookupReference('restPeriod2').setValue(0);
		}
		if(me.lookupReference('cmbRule3DurationDaily').getValue()!=null
			&& me.lookupReference('cmbRule3DurationDaily').getValue().startsWith('REST')){
			me.lookupReference('restPeriod3').enable();
		}else{
			me.lookupReference('restPeriod3').disable();
			me.lookupReference('restPeriod3').setValue(0);
		}
	}
	
});
