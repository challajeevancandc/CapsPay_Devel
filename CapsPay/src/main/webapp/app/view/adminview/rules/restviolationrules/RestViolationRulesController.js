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
	
	onEffectiveDateSelect : function(combo, record, eOpts){
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(new Date(record.get('effectiveDate')));
		this.fetchRestViolationRuleDetail(this.restViolationRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store restViolationRuleId
			this.restViolationRuleId = selectedRecord.get('restViolationRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('restViolationRulesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var restViolationRuleEfectiveDateComboStore = this.getStore('restViolationRuleEffectiveDateComboList');
			restViolationRuleEfectiveDateComboStore.getProxy().setExtraParams({
				restViolationRuleId : selectedRecord.get('restViolationRuleId')
			});
			restViolationRuleEfectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if(records.length > 0){
						me.lookupReference('effectiveDateList').setValue(restViolationRuleEfectiveDateComboStore.first().data.effectiveDate);
						me.lookupReference('effectiveDate').setValue(new Date(restViolationRuleEfectiveDateComboStore.first().data.effectiveDate));
						//load rest violation rule detail
						me.fetchRestViolationRuleDetail(selectedRecord.get('restViolationRuleId'),me.lookupReference('effectiveDate').getRawValue());
					}
				}
			});
			
			/*//load rest violation rule detail
			me.fetchRestViolationRuleDetail(selectedRecord.get('restViolationRuleId'),null);*/
		}
	},
	
	fetchRestViolationRuleDetail : function(restViolationRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if(effectiveDate ==  null){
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
				if(records.length > 0){
					//change of day detail data
					var restViolationRuleDetailData = records;
					if(restViolationRuleDetailData){
						var effectiveDate = new Date();
						//populate the change of day detail  
						for(var i = 0; i < restViolationRuleDetailData.length; i++){
							var restViolationRuleDetailModel = Ext.create('CapsPay.model.rules.RestViolationRuleDetail');
							Ext.apply(restViolationRuleDetailModel.data,restViolationRuleDetailData[i].data);
							if(restViolationRuleDetailModel.get('effectiveDate')){
								effectiveDate = Ext.util.Format.date(new Date(restViolationRuleDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('restViolationRuleDetailForm').loadRecord(restViolationRuleDetailModel);
							me.lookupReference('effectiveDate').setValue(new Date(effectiveDate));
						}
					}
				}
			}
		});
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		this.formFieldValues = this.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = this.lookupReference('effectiveDateList').getStore();
		if(me.lookupReference('restViolationRulesForm').isValid() && me.isValidContent()){
		if(this.formFieldValues.restViolationRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
			if(this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()){
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
				if(recordIndex > -1){
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO)
				} else { // create new effective date
					this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
					me.getConfirmation('Do you want to create a new effective-dated row?','Confirm');
					//Helper.showConfirmation('Do you want to create a new effective-dated row?','Confirm',me.save(me));
				}
			} else { // update record
				me.save(me);
			}
		}
		else{ //new record 
			//me.save(me);
			me.getConfirmation('Do you want to create a new effective-dated row?','Confirm');
			//Helper.showConfirmation('Do you want to create a new effective-dated row?','Confirm',me.save(me));
		}
	}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					me.save(me);
				} else {
					return;
				}
			}

		});
	},
	
	updateDetailId : function(formValues , isNewRecordUnderSameRestViolationRuleId){
		if(isNewRecordUnderSameRestViolationRuleId){
			var restViolationRuleDetailDtoList = formValues.restViolationRuleDetailDtoList;
			for(var i = 0 ; i < restViolationRuleDetailDtoList.length ; i++){
				restViolationRuleDetailDtoList[i].restViolationRuleDetailId = null;
			} 
		}
		return formValues;
	},
	
	prepareRequestObject : function(){
		var me = this;	
		this.currentForm = this.lookupReference('restViolationRulesForm');
		this.currentGrid = this.lookupReference('restViolationRulesGrid');
		var restViolationRule = this.lookupReference('restViolationRuleForm').getValues();
		var restViolationRuleDetails = this.lookupReference('restViolationRuleDetailForm').getValues();
		var effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		restViolationRuleDetails.effectiveDate = effectiveDate;
		var restViolationDetails = [];
		restViolationDetails.push(restViolationRuleDetails);
		restViolationRule.restViolationRuleDetailDtoList = restViolationDetails;
		this.formFieldValues = restViolationRule;
		return this.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		//get the form values
		var copyRuleName = this.lookupReference('ruleNameField').getValue()+ " - Copy";
		this.formFieldValues.ruleName = copyRuleName;
		this.formFieldValues.restViolationRuleId = null;
		var restViolationRuleDetailDtoList = this.formFieldValues.restViolationRuleDetailDtoList;
		//if(me.restViolationRuleDetailId != null){
			for(var i = 0 ; i < restViolationRuleDetailDtoList.length ; i++){
				restViolationRuleDetailDtoList[i].restViolationRuleId = null;
				restViolationRuleDetailDtoList[i].restViolationRuleDetailId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('restViolationRulesGrid'),this.lookupReference('restViolationRulesForm').getForm(), me.formFieldValues);
	},
	
	save : function(me){
		var me = this;
		if(me.currentForm.isValid() && me.isValidContent()){
			// update the record
			if (me.formFieldValues.restViolationRuleId != null && me.formFieldValues.restViolationRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.restViolationRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('restViolationRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('restViolationRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('restViolationRulesForm').reset();
	},
	
		
	isValidContent : function(){
		//weekly duration
		var txtWeekly5DayDurationBand1 = this.lookupReference('txtWeekly5DayDurationBand1').getValue();
		var txtWeekly5DayDurationBand2 = this.lookupReference('txtWeekly5DayDurationBand2').getValue();
		var txtWeekly6DayDuration = this.lookupReference('txtWeekly6DayDuration').getValue();
		var txtWeekly7DayDuration = this.lookupReference('txtWeekly7DayDuration').getValue();
		var txtWeeklyDay1StartTime = this.lookupReference('txtWeeklyDay1StartTime').getValue();
		
		//weekly payment
		var cmbWeekly5DayPaymentBand1 = this.lookupReference('cmbWeekly5DayPaymentBand1').getValue();
		var cmbWeekly5DayPaymentBand2 = this.lookupReference('cmbWeekly5DayPaymentBand2').getValue();
		var cmbWeekly6DayPayment = this.lookupReference('cmbWeekly6DayPayment').getValue();
		var cmbWeekly7DayPayment = this.lookupReference('cmbWeekly7DayPayment').getValue();
		//length
		var txtWeekly5DayWeekendLengthBand1 = this.lookupReference('txtWeekly5DayWeekendLengthBand1').getValue();
		var txtWeekly5DayWeekendLengthBand2 = this.lookupReference('txtWeekly5DayWeekendLengthBand2').getValue();
		var txtWeekly6DayWeekendLength = this.lookupReference('txtWeekly6DayWeekendLength').getValue();
		var txtWeekly7DayWeekendLength = this.lookupReference('txtWeekly7DayWeekendLength').getValue();
		//daily band
		var dailyBand1 = this.lookupReference('dailyBand1').getValue();
		var dailyBand2 = this.lookupReference('dailyBand2').getValue();
		var dailyBand3 = this.lookupReference('dailyBand3').getValue();
		// daily band duration
		var cmbRule1DurationDaily = this.lookupReference('cmbRule1DurationDaily');//.getValue();
		var cmbRule2DurationDaily = this.lookupReference('cmbRule2DurationDaily');//.getValue();
		var cmbRule3DurationDaily = this.lookupReference('cmbRule3DurationDaily');//.getValue();
		// daily penalty pmt
		var cmbRule1PaymentDaily = this.lookupReference('cmbRule1PaymentDaily');//.getValue();
		var cmbRule2PaymentDaily = this.lookupReference('cmbRule2PaymentDaily');//.getValue();
		var cmbRule3PaymentDaily = this.lookupReference('cmbRule3PaymentDaily');//.getValue();
		if((this.lookupReference('portalToPortalCheckBox').getValue()) &&
		((this.lookupReference('includeTravelAmCheckBox').getValue())||(this.lookupReference('includeTravelPmCheckBox').getValue())
				||(this.lookupReference('includeMakeupAmCheckBox').getValue())||(this.lookupReference('includeMakeupAmCheckBox').getValue()))		
		){
			Helper.showMessage('Error','You cannot mix Portal To Portal with any of the Include options',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		/*if((parseFloat(dailyBand1) > 0) && (((cmbRule1DurationDaily == null) || (cmbRule1DurationDaily.length <= 0) && ((cmbRule1PaymentDaily != null)&&(cmbRule1PaymentDaily.length > 0)) )
		|| ((cmbRule1DurationDaily != null) && (cmbRule1DurationDaily.length > 0) && ((cmbRule1PaymentDaily == null) || (cmbRule1PaymentDaily.length <= 0)))		
		) ) {
			Helper.showMessage('Error','Either both or neither of the Daily Band 1 rules must be completed',null,Ext.MessageBox.ERROR);
			return false;
		}*/
		
		if((parseFloat(dailyBand1) > 0) && (((cmbRule1DurationDaily.getRawValue() == '') || (cmbRule1DurationDaily.getRawValue().trim().length <= 0) && ((cmbRule1PaymentDaily.getRawValue().trim() != '')&&(cmbRule1PaymentDaily.getRawValue().trim().length > 0)) )
				|| ((cmbRule1DurationDaily.getRawValue().trim() != '') && (cmbRule1DurationDaily.getRawValue().trim().length > 0) && ((cmbRule1PaymentDaily.getRawValue().trim() == '') || (cmbRule1PaymentDaily.getRawValue().trim().length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 1 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}
		
		/*if((parseFloat(dailyBand2) > 0) && (((cmbRule1DurationDaily == null) || (cmbRule2DurationDaily.length <= 0) && ((cmbRule2PaymentDaily != null)&&(cmbRule2PaymentDaily.length > 0)) )
				|| ((cmbRule2DurationDaily != null) && (cmbRule2DurationDaily.length > 0) && ((cmbRule2PaymentDaily == null) || (cmbRule2PaymentDaily.length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 2 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}*/
		
		if((parseFloat(dailyBand2) > 0) && (((cmbRule1DurationDaily.getRawValue().trim() == '') || (cmbRule1DurationDaily.getRawValue().length <= 0) && ((cmbRule2PaymentDaily.getRawValue().trim() != '')&&(cmbRule2PaymentDaily.getRawValue().trim().length > 0)) )
				|| ((cmbRule1DurationDaily.getRawValue().trim() != '') && (cmbRule1DurationDaily.getRawValue().trim().length > 0) && ((cmbRule2PaymentDaily.getRawValue().trim() == '') || (cmbRule2PaymentDaily.getRawValue().trim().length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 2 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}
		/*if((parseFloat(dailyBand3) > 0) && (((cmbRule3DurationDaily == null) || (cmbRule3DurationDaily.length <= 0) && ((cmbRule3PaymentDaily != null)&&(cmbRule3PaymentDaily.length > 0)) )
				|| ((cmbRule3DurationDaily != null) && (cmbRule3DurationDaily.length > 0) && ((cmbRule3PaymentDaily == null) || (cmbRule3PaymentDaily.length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 3 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}*/
		if((parseFloat(dailyBand3) > 0) && (((cmbRule3DurationDaily.getRawValue().trim() == '') || (cmbRule3DurationDaily.getRawValue().trim().length <= 0) && ((cmbRule3PaymentDaily.getRawValue().trim() != '')&&(cmbRule3PaymentDaily.getRawValue().trim().length > 0)) )
				|| ((cmbRule3DurationDaily.getRawValue().trim() != '') && (cmbRule3DurationDaily.getRawValue().trim().length > 0) && ((cmbRule3PaymentDaily.getRawValue().trim() == '') || (cmbRule3PaymentDaily.getRawValue().trim().length <= 0)))		
				) ) {
					Helper.showMessage('Error','Either both or neither of the Daily Band 3 rules must be completed',null,Ext.MessageBox.ERROR);
					return false;
				}
		
		if((parseFloat(dailyBand2) > 0) && (parseFloat(dailyBand2) >= parseFloat(dailyBand1))) {
			Helper.showMessage('Error','If entered, Daily Band 2 Period Hours must be less than Daily Band 1 Period Hours',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(dailyBand3) > 0) && ((parseFloat(dailyBand3) >= parseFloat(dailyBand1))
		||	(parseFloat(dailyBand3) >= parseFloat(dailyBand2))	
		)) {
			Helper.showMessage('Error','If entered, Daily Band 3 Period Hours must be less than Daily Band 1 and 2 Period Hours',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(txtWeekly5DayDurationBand1) > 0) && ((cmbWeekly5DayPaymentBand1 == null) || (cmbWeekly5DayPaymentBand1.length <= 0) 
			|| (txtWeekly5DayWeekendLengthBand1 == null) || (txtWeekly5DayWeekendLengthBand1.length <= 0))){
			
			Helper.showMessage('Error','If Weekly 5-Day Band 1 Period Hours are entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(txtWeekly5DayDurationBand2) > 0) && (parseFloat(txtWeekly5DayDurationBand1) == 0)) {
			Helper.showMessage('Error','If Weekly 5-Day Band 2 fields entered then the Weekly 5-Day Band 1 fields must also be entered',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(txtWeekly5DayDurationBand2) > 0) && ((cmbWeekly5DayPaymentBand2 == null) 	
				|| (cmbWeekly5DayPaymentBand2 <= 0) 
				|| (txtWeekly5DayWeekendLengthBand2 == null) 
				|| (txtWeekly5DayWeekendLengthBand2 <= 0) )) {
			Helper.showMessage('Error','If Weekly 5-Day Band 2 Period Hours are entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(txtWeekly6DayDuration) > 0) && ((cmbWeekly6DayPayment == null) 
				|| (cmbWeekly6DayPayment <= 0) 
				|| (txtWeekly6DayWeekendLength == null) 
				|| (txtWeekly6DayWeekendLength <= 0) )) {
			Helper.showMessage('Error','If Weekly 6-Day Duration is entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(txtWeekly7DayDuration) > 0) && ((cmbWeekly7DayPayment == null) 
				|| (cmbWeekly7DayPayment <= 0) 
				|| (txtWeekly7DayWeekendLength == null) 
				|| (txtWeekly7DayWeekendLength <= 0) )) {
			Helper.showMessage('Error','If Weekly 7-Day Duration is entered then the associated Payment and Length fields must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(cmbWeekly5DayPaymentBand2) > 0) && (parseFloat(txtWeeklyDay1StartTime) == 0)) {
			Helper.showMessage('Error','If Weekly 5-Day Band 2 Period Hours are entered then Weekly Day 1 Start Time must also be completed',null,Ext.MessageBox.ERROR);
			return false;
		}
		
		if((parseFloat(cmbWeekly5DayPaymentBand2) == 0) && (parseFloat(txtWeeklyDay1StartTime) > 0.00)) {
			Helper.showMessage('Error','If Weekly Day 1 Start Time is entered then Weekly 5-Day Band 2 fields must also be completed',null,Ext.MessageBox.ERROR);
//			this.lookupReference('weekOtAfterField').focus();
			return false;
		}
		
		
		return true;
	}
});
