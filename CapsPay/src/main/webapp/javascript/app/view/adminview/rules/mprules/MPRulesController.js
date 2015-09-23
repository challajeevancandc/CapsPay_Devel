/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mprules-viewctrl',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	formFieldValues : '',
	mpRuleDetailId : null,
	mpRuleMealId : null,
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me =  this;
			//Getting the current form object
			this.currentForm = this.lookupReference('mpRulesForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			//Load effective dated rows combo store
			var mpRulesEffectiveDateComboStore = this.getStore('mpRulesEffectiveDateComboList');
			mpRulesEffectiveDateComboStore.getProxy().setExtraParams({
				mpRuleId : selectedRecord.get('mpRuleId')
			});
			mpRulesEffectiveDateComboStore.load();
			
			//load ot rule header detail 
			var mpRuleDetailStore = Helper.getStoreObject('mpRulesController/getMPRuleDetailList','CapsPay.model.rules.MPRules',{mpRuleId : selectedRecord.get('mpRuleId')},false);
			mpRuleDetailStore.load(function(records, operation,success) {
				if (success) {
					debugger;
					
					//write code here to populate the header detail 
					//this.formFieldValues = records;
					//me.mpRuleDetailId = null;
					//me.mpRuleMealId = null;
					//me.currentForm.loadRecord(records);
				}
			});
		
		}
	},
	
	//saving/updating the form
	onSaveBtnClick : function(btn) {
		var me = this;	
		this.currentForm = this.lookupReference('mpRulesForm');
		this.currentGrid = this.lookupReference('mpRulesGrid');
		
		var mpRule = this.lookupReference('mpRuleNameForm').getValues();
//		mpRule.isActive = this.lookupReference('isActive').getValue() ? 1 : 0;
//		mpRule.isStandardRule = this.lookupReference('isStandardRule').getValue() ? 1 : 0;
		var mpRuleDetail = this.lookupReference('mpRuleDetailForm').getValues();
		var mpRuleMeal = this.lookupReference('mpRuleMealForm').getValues();
		
		
		//get Day1-5 ot rule header detail
		var meal1_mpRuleMeal = this.lookupReference('meal1Form').getValues();
		Ext.apply(meal1_mpRuleMeal,mpRuleMeal);
		//get Day6 ot rule header detail
		var meal2_mpRuleMeal = this.lookupReference('meal2Form').getValues();
		Ext.apply(meal2_mpRuleMeal,mpRuleMeal);
		//get Day7 ot rule header detail
		var meal3_mpRuleMeal = this.lookupReference('meal3Form').getValues();
		Ext.apply(meal3_mpRuleMeal,mpRuleMeal);
		
		// creating mpRuleMeal list
		var mpRuleMealDtoList = [];
		mpRuleMealDtoList.push(meal1_mpRuleMeal);
		mpRuleMealDtoList.push(meal2_mpRuleMeal);
		mpRuleMealDtoList.push(meal3_mpRuleMeal);
//		if(this.lookupReference('longDayRuleCombo').getValue() != null){
//			mpRuleDetail.otRuleLongDayId = this.lookupReference('longDayRuleCombo').getValue();
//		}
//		else{
//			mpRuleDetail.otRuleLongDayId = null;
//		}
		//updating mpRuleId and otruleheaderid in case of update
		if(me.mpRuleDetailId != null){
			mpRuleDetail.mpRuleDetailId = me.mpRuleDetailId;
			mpRuleDetail.mpRuleId = mpRule.mpRuleId;
		}
		//updating otruledetailid and otruleheaderid in case of update
		if(me.mpRuleMealId != null){
			for(var i = 0 ; i < mpRuleMealDtoList.length ; i++){
				mpRuleMealDtoList[0].mpRuleMealId = me.mpRuleMealId;
				mpRuleMealDtoList[0].mpRuleDetailId = me.mpRuleDetailId;
			} 
		}
		
		mpRuleDetail.mpRuleMealDtoList = mpRuleMealDtoList;
		mpRule.mpRuleDetailDto = mpRuleDetail;
		this.formFieldValues = mpRule;
		
		// checking effective date exists or not
		var effeticeDateListStore = this.lookupReference('mpRulesEffectiveDateList').getStore();
		if(this.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0){
			var recordIndex = effeticeDateListStore.findExact('effectiveDate', this.lookupReference('effectiveDate').getRawValue());
			if(recordIndex > -1){
				helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO)
			} else {
				Helper.showConfirmation('Do you want to create a new effective-dated row?','Confirm',me.save);
			}
		}
		else{
			me.save();
		}
			
	},
	
	save : function(){
		var me = this;
		debugger;
		if(me.currentForm.isValid() && me.isValidContent()){
			// update the record
			if (me.formFieldValues.mpRuleId != null && me.formFieldValues.mpRuleId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
		}
	},
	
	onClearBtnClick : function(){
		this.formFieldValues = '';
		this.mpRuleDetailId = null;
		this.mpRuleMealId = null;
		this.lookupReference('mpRulesForm').reset();
	},
	
	isValidContent : function(){
		debugger;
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
//			this.lookupReference('nfMeal1Intervals').focus();
			return false;
		}
		
			
		return true;
	}
});
