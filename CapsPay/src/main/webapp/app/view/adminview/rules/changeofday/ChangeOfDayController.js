/**
 * Admin's rules - Change Of Day view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofday.ChangeOfDayController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-changeofday-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.model.rules.ChangeOfDayDetail'],
	formFieldValues : '',
	changeOfDayRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts){
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchChangeOfDayDetail(this.changeOfDayRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate');//Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store changeOfDayId
			this.changeOfDayRuleId = selectedRecord.get('changeOfDayRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('changeOfDayForm');
			// load record in form
			this.currentForm.reset();
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var changeOfDayEfectiveDateComboStore = this.getStore('changeOfDayEfectiveDateComboList');
			changeOfDayEfectiveDateComboStore.getProxy().setExtraParams({
				changeOfDayRuleId : selectedRecord.get('changeOfDayRuleId')
			});
			changeOfDayEfectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if(records.length > 0){
						//load change of day rule detail
						me.fetchChangeOfDayDetail(selectedRecord.get('changeOfDayRuleId'), null);
					}
				}
			});
			
			
		}
	},
	
	fetchChangeOfDayDetail : function(changeOfDayRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if(effectiveDate ==  null){
			 paramsObject = {
					 'changeOfDayRuleId' : changeOfDayRuleId
					};
		} else {
			 paramsObject =	{
				 'changeOfDayRuleId' : changeOfDayRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var changeOfDayDetailStore = Helper.getStoreObject('changeOfDayController/getChangeOfDayRulesDetailsList','CapsPay.model.rules.ChangeOfDayDetail',paramsObject,false);
		changeOfDayDetailStore.load(function(records, operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					//change of day detail data
					var changeOfDayDetailData = records;
					if(changeOfDayDetailData){
						var effectiveDate = new Date();
						//populate the change of day detail  
						for(var i = 0; i < changeOfDayDetailData.length; i++){
							var changeOfDayDetailModel = Ext.create('CapsPay.model.rules.ChangeOfDayDetail');
							Ext.apply(changeOfDayDetailModel.data,changeOfDayDetailData[i].data);
							if(changeOfDayDetailModel.get('effectiveDate')){
								effectiveDate = changeOfDayDetailModel.get('effectiveDate'); /*Ext.util.Format.date(new Date(changeOfDayDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());*/
								me.currentEffectiveDate = changeOfDayDetailModel.get('effectiveDate');
							}
							me.lookupReference('effectiveDate').setValue(effectiveDate);
							if(me.lookupReference('effectiveDateList').getStore().getCount() > 0){
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							me.lookupReference('detailForm').loadRecord(changeOfDayDetailModel);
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
		if(me.currentForm.isValid()) {
		if(this.formFieldValues.changeOfDayRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
			if(this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()){
				var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
				if(recordIndex > -1){
					Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
				} else { // create new effective date
					//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
					me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.changeOfDayRuleId);
				}
			} else { // update record
				me.save(me);
			}
		}
		else{ //new record 
			me.getConfirmation('Do you want to create a new effective-dated row?','Confirm', me.formFieldValues.changeOfDayRuleId);
		}
		}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, changeOfDayRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(changeOfDayRuleId != '' && changeOfDayRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(changeOfDayRuleId != '' && changeOfDayRuleId != undefined){
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	
	updateDetailId : function(formValues , isNewRecordUnderSameChangeOfDayRuleId){
		if(isNewRecordUnderSameChangeOfDayRuleId){
			var changeOfDayRuleDetailDtoList = formValues.changeOfDayRuleDetailDtoList;
			for(var i = 0 ; i < changeOfDayRuleDetailDtoList.length ; i++){
				changeOfDayRuleDetailDtoList[i].changeOfDayRuleDetailId = null;
			} 
		}
		return formValues;
	},
	
	prepareRequestObject : function(){
		var me = this;	
		this.currentForm = this.lookupReference('changeOfDayForm');
		this.currentGrid = this.lookupReference('changeOfDayGrid');
		var changeOfDay = this.lookupReference('changeOfDayInfoForm').getValues();
		var changeOfDayDetails = this.lookupReference('detailForm').getValues();
		var effectiveDate = this.lookupReference('effectiveDate').getRawValue();
		changeOfDayDetails.effectiveDate = effectiveDate;
		var changeOfDayRuleDetails = [];
		changeOfDayRuleDetails.push(changeOfDayDetails);
		changeOfDay.changeOfDayRuleDetailDtoList = changeOfDayRuleDetails;
		this.formFieldValues = changeOfDay;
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
		this.formFieldValues.changeOfDayRuleId = null;
		var changeOfDayRuleDetailDtoList = this.formFieldValues.changeOfDayRuleDetailDtoList;
		//if(me.changeOfDayRuleDetailId != null){
			for(var i = 0 ; i < changeOfDayRuleDetailDtoList.length ; i++){
				changeOfDayRuleDetailDtoList[i].changeOfDayRuleId = null;
				changeOfDayRuleDetailDtoList[i].changeOfDayRuleDetailId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('changeOfDayGrid'),this.lookupReference('changeOfDayForm').getForm(), me.formFieldValues);
	},
	
	//Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid,	currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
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
	
	save : function(controller){
		var me = controller;
		if(me.currentForm.isValid()){
			// update the record
			if (me.formFieldValues.changeOfDayRuleId != null && me.formFieldValues.changeOfDayRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.changeOfDayRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('changeOfDayForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('changeOfDayForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('changeOfDayForm').reset();
	},
	
	onRefreshBtnClick : function(btn) {
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.reloadGrid(this.lookupReference('changeOfDayGrid'), this.lookupReference('changeOfDayForm'));
	}

});
