/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mprules-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.model.rules.MPRuleMeal'],
	formFieldValues : '',
	mpRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts){
		Helper.showProgressWin('Loading...','Please wait...');
		this.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		this.fetchMpRuleDetail(this.mpRuleId, record.get('effectiveDate').toString());
		this.currentEffectiveDate = record.get('effectiveDate'); //Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store mpRuleId
			this.mpRuleId = selectedRecord.get('mpRuleId');
			//Getting the current form object
			this.currentForm = this.lookupReference('mpRulesForm');
			// load record in form
			this.currentForm.reset();
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var mpRulesEffectiveDateComboStore = this.getStore('mpRulesEffectiveDateComboList');
			mpRulesEffectiveDateComboStore.getProxy().setExtraParams({
				mpRuleId : selectedRecord.get('mpRuleId')
			});
			//mpRulesEffectiveDateComboStore.load();
			mpRulesEffectiveDateComboStore.load(function(records,operation,success){
				if(success){
					if (records.length > 0) {
						//fetch mp rule detail
						me.fetchMpRuleDetail(selectedRecord.get('mpRuleId'), null);
					}
					
				}
			});	
		}
	},
	
	fetchMpRuleDetail : function(mpRuleId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if(effectiveDate ==  null){
			 paramsObject = {
					 'mpRuleId' : mpRuleId
					};
		} else {
			 paramsObject =	{
				 'mpRuleId' : mpRuleId,
				 'effectiveDate' : effectiveDate
				};
		}
		var mpRuleDetailStore = Helper.getStoreObject('mpRulesController/getMPRuleDetailList','CapsPay.model.rules.MPRules',paramsObject,false);
		mpRuleDetailStore.load(function(records, operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					//mp rule detail data
					var mpRuleDetailData = records[0];
					var effectiveDate = new Date();
					if(mpRuleDetailData.get('effectiveDate')) {
						effectiveDate = mpRuleDetailData.get('effectiveDate'); 
						me.currentEffectiveDate = mpRuleDetailData.get('effectiveDate');
					}
					me.lookupReference('mpRuleDetailForm').loadRecord(mpRuleDetailData);
					me.lookupReference('effectiveDate').setValue(effectiveDate);
					if(me.lookupReference('effectiveDateList').getStore().getCount() > 0){
						var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
						var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
						if (index > -1) {
							me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
						}
					}
					//mp rule meal detail data
					var mpRuleMealDetailData = records[0].get('mpRuleHeaderDetailDtoList');
					//populate the header detail 
					if(mpRuleMealDetailData){
						for(var i = 0; i < mpRuleMealDetailData.length; i++){
							var mpRuleMealDetailModel = Ext.create('CapsPay.model.rules.MPRuleMeal');
							Ext.apply(mpRuleMealDetailModel.data,mpRuleMealDetailData[i]);
							if(mpRuleMealDetailData[i].mealNumber == '1' ){
								me.lookupReference('meal1Form').loadRecord(mpRuleMealDetailModel);
							}
							else if(mpRuleMealDetailData[i].mealNumber == '2' ){
								me.lookupReference('meal2Form').loadRecord(mpRuleMealDetailModel);
							}
							else if(mpRuleMealDetailData[i].mealNumber == '3' ){
								me.lookupReference('meal3Form').loadRecord(mpRuleMealDetailModel);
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
		this.formFieldValues = this.prepareRequestObject();
		// checking effective date exists or not
		var effeticeDateListStore = this.lookupReference('effectiveDateList').getStore();
		if(me.currentForm.isValid() && me.isValidContent()) {
			if(this.formFieldValues.mpRuleId != '' && this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
				if(this.currentEffectiveDate != this.lookupReference('effectiveDate').getRawValue()){
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
					if(recordIndex > -1){
						Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
					} else { // create new effective date
						//this.formFieldValues = me.updateDetailId(this.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' ,me.formFieldValues.mpRuleId);
					}
				} else { // update record
					me.save(me);
				}
			}
			else{ //new record 
				me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.mpRuleId);
			}
		}
			
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, mpRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(mpRuleId != '' && mpRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(mpRuleId != '' && mpRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues , isNewRecordUnderSameMpRuleId) {
			var mpRuleDetailList = formValues.mpRuleHeaderDto.mpRuleHeaderDetailDtoList;
			for(var i = 0 ; i < mpRuleDetailList.length ; i++){
				mpRuleDetailList[i].mpRuleDetailId = null;
				if (isNewRecordUnderSameMpRuleId) {
					//mpRuleDetailList[i].mpRuleDetailId = null;
					mpRuleDetailList[i].mpRuleMealId = null;
					formValues.mpRuleHeaderDto.mpRuleDetailId = null;
				}
			}
			return formValues;
		
	},
	
	prepareRequestObject : function(){
		this.currentForm = this.lookupReference('mpRulesForm');
		this.currentGrid = this.lookupReference('mpRulesGrid');
		var mpRule = this.lookupReference('mpRuleNameForm').getValues();
		var mpRuleDetail = this.lookupReference('mpRuleDetailForm').getValues();
		
		//get meal 1 detail
		var meal1_mpRuleMeal = this.lookupReference('meal1Form').getValues();
		//get meal 2 detail
		var meal2_mpRuleMeal = this.lookupReference('meal2Form').getValues();
		//get meal 3 detail
		var meal3_mpRuleMeal = this.lookupReference('meal3Form').getValues();
		
		// creating mpRuleMeal list
		var mpRuleMealDtoList = [];
		mpRuleMealDtoList.push(meal1_mpRuleMeal);
		mpRuleMealDtoList.push(meal2_mpRuleMeal);
		mpRuleMealDtoList.push(meal3_mpRuleMeal);
		
		mpRuleDetail.mpRuleHeaderDetailDtoList = mpRuleMealDtoList;
		mpRule.mpRuleHeaderDto = mpRuleDetail;
		this.formFieldValues = mpRule;
		return mpRule;
		
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		this.formFieldValues = this.prepareRequestObject();
		//get the form values
		var copyRuleName = this.lookupReference('mpNameField').getValue()+ " - Copy";
		this.formFieldValues.mpName = copyRuleName;
		this.formFieldValues.mpRuleId = null;
		this.formFieldValues.mpRuleHeaderDto.mpRuleDetailId = null;
		this.formFieldValues.mpRuleHeaderDto.mpRuleId = null;
		var mpRuleMealDtoList = this.formFieldValues.mpRuleHeaderDto.mpRuleHeaderDetailDtoList;
		//if(me.mpRuleDetailId != null){
			for(var i = 0 ; i < mpRuleMealDtoList.length ; i++){
				mpRuleMealDtoList[i].mpRuleMealId = null;
				mpRuleMealDtoList[i].mpRuleDetailId = null;
			} 
		//}
		// code to copy record
		this.showConfirmation('Confirm that you want to copy this row to "'+ copyRuleName + '"?', 'Confirm?',Helper.COPY_OPERATION,
				this.lookupReference('mpRulesGrid'),this.lookupReference('mpRulesForm').getForm(), me.formFieldValues);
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
		if(me.currentForm.isValid() && me.isValidContent()){
			// update the record
			if (me.formFieldValues.mpRuleId != null && me.formFieldValues.mpRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.mpRuleId = null;
		this.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('mpRulesForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', this.lookupReference('mpRulesForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		this.lookupReference('effectiveDateList').getStore().removeAll();
		this.lookupReference('mpRulesForm').reset();
	},
	
	isValidContent : function(){
		if(parseFloat(this.lookupReference('nfMealLengthMinimum').getValue()) > parseFloat(this.lookupReference('nfMealLengthMaximum').getValue())){
			Helper.showMessage('Error','Min. Meal Length cannot be more than Max. Meal Length',null,Ext.MessageBox.ERROR);
			this.lookupReference('nfMealLengthMinimum').focus();
			return false;
		}
		
		if((parseFloat(this.lookupReference('txtMpBuyoutAmount').getValue()) == 0) && (parseInt(this.lookupReference('nfIntervalMinutes').getValue()) == 0)){
			Helper.showMessage('Error','First or Only Interval must be greater than zero',null,Ext.MessageBox.ERROR);
			this.lookupReference('nfIntervalMinutes').focus();
			return false;
		}
		
		if((parseFloat(this.lookupReference('txtMpBuyoutAmount').getValue()) == 0) && (parseInt(this.lookupReference('nfMeal1Intervals').getValue()) == 0)){
			Helper.showMessage('Error','Meal 1 Interval must be greater than zero',null,Ext.MessageBox.ERROR);
			this.lookupReference('nfMeal1Intervals').focus();
			return false;
		}
		
		if((this.lookupReference('cbMealNdInGoldTime').getValue() == 1 || this.lookupReference('cbMealsNd').getValue() == 1) 
				&& (this.lookupReference('cbSubtractMealInGoldTime').getValue() == 1)) {
			Helper.showMessage('Error','Subtract Meal cannot be selected when either ND option is also selected',null,Ext.MessageBox.ERROR);
			return false;
		}
		
			
		return true;
	}
});
