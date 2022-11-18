/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.rules.mprules.MPRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-mprules-viewctrl',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	requires : ['CapsPay.model.rules.MPRuleMeal'],
	formFieldValues : '',
	mpRuleId : null,
	currentEffectiveDate : null,

	onEffectiveDateSelect : function(combo, record, eOpts) {
		var me = this;
		Helper.showProgressWin('Loading...', 'Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchMpRuleDetail(me.mpRuleId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate'); // Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			// store mpRuleId
			me.mpRuleId = selectedRecord.get('mpRuleId');
			// Getting the current form object
			me.currentForm = me.lookupReference('mpRulesForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);

			// Load effective dated rows combo store
			var mpRulesEffectiveDateComboStore = me.getStore('mpRulesEffectiveDateComboList');
			mpRulesEffectiveDateComboStore.getProxy().setExtraParams({
				mpRuleId : selectedRecord.get('mpRuleId')
			});
			// mpRulesEffectiveDateComboStore.load();
			mpRulesEffectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// fetch mp rule detail
						me.fetchMpRuleDetail(selectedRecord.get('mpRuleId'), null);
					}

				}
			});
		}
	},

	fetchMpRuleDetail : function(mpRuleId, effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'mpRuleId' : mpRuleId
			};
		} else {
			paramsObject = {
				'mpRuleId' : mpRuleId,
				'effectiveDate' : effectiveDate
			};
		}
		var mpRuleDetailStore = Helper.getStoreObject('mpRulesController/getMPRuleDetailList', 'CapsPay.model.rules.MPRules', paramsObject, false);
		mpRuleDetailStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (operation._response.responseText != "" && operation._response.responseText != undefined) {
					// mp rule detail data
					var mpRuleDetailData = records[0];
					var effectiveDate = new Date();
					if (mpRuleDetailData.get('effectiveDate')) {
						effectiveDate = mpRuleDetailData.get('effectiveDate');
						me.currentEffectiveDate = mpRuleDetailData.get('effectiveDate');
					}
					me.lookupReference('mpRuleDetailForm').loadRecord(mpRuleDetailData);
					me.lookupReference('effectiveDate').setValue(effectiveDate);
					if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
						var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
						var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
						if (index > -1) {
							me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
						}
					}
					// mp rule meal detail data
					var mpRuleMealDetailData = records[0].get('mpRuleHeaderDetailDtoList');
					// populate the header detail
					if (mpRuleMealDetailData) {
						for (var i = 0; i < mpRuleMealDetailData.length; i++ ) {
							var mpRuleMealDetailModel = Ext.create('CapsPay.model.rules.MPRuleMeal');
							Ext.apply(mpRuleMealDetailModel.data, mpRuleMealDetailData[i]);
							if (mpRuleMealDetailData[i].mealNumber == '1') {
								if(mpRuleMealDetailData[i].isWeeklyMeal==1){
									me.lookupReference('weeklyMeal1Form').loadRecord(mpRuleMealDetailModel);
								}else{
									me.lookupReference('meal1Form').loadRecord(mpRuleMealDetailModel);	
								}
							} else if (mpRuleMealDetailData[i].mealNumber == '2') {
								if(mpRuleMealDetailData[i].isWeeklyMeal==1){
									me.lookupReference('weeklyMeal2Form').loadRecord(mpRuleMealDetailModel);
								}else{
									me.lookupReference('meal2Form').loadRecord(mpRuleMealDetailModel);	
								}
							} else if (mpRuleMealDetailData[i].mealNumber == '3') {
								if(mpRuleMealDetailData[i].isWeeklyMeal==1){
									me.lookupReference('weeklyMeal3Form').loadRecord(mpRuleMealDetailModel);
								}else{
									me.lookupReference('meal3Form').loadRecord(mpRuleMealDetailModel);	
								}
							}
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
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (me.formFieldValues.mpRuleId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information', 'That effective date already exist - select it from the drop-down before making changes', null, Ext.MessageBox.INFO);
					} else { // create new effective date
						// me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.mpRuleId);
					}
				} else { // update record
					me.save(me);
				}
			} else { // new record
				me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm', me.formFieldValues.mpRuleId);
			}
		}

	},

	// Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, mpRuleId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (mpRuleId != '' && mpRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (mpRuleId != '' && mpRuleId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues, isNewRecordUnderSameMpRuleId) {
		var mpRuleDetailList = formValues.mpRuleHeaderDto.mpRuleHeaderDetailDtoList;
		for (var i = 0; i < mpRuleDetailList.length; i++ ) {
			mpRuleDetailList[i].mpRuleDetailId = null;
			if (isNewRecordUnderSameMpRuleId) {
				// mpRuleDetailList[i].mpRuleDetailId = null;
				mpRuleDetailList[i].mpRuleMealId = null;
				formValues.mpRuleHeaderDto.mpRuleDetailId = null;
			}
		}
		return formValues;

	},

	prepareRequestObject : function() {
		var me = this;
		me.currentForm = me.lookupReference('mpRulesForm');
		me.currentGrid = me.lookupReference('mpRulesGrid');
		var mpRule = me.lookupReference('mpRuleNameForm').getValues();
		var mpRuleDetail = me.lookupReference('mpRuleDetailForm').getValues();

		// get meal 1 detail
		var meal1_mpRuleMeal = me.lookupReference('meal1Form').getValues();
		// get meal 2 detail
		var meal2_mpRuleMeal = me.lookupReference('meal2Form').getValues();
		// get meal 3 detail
		var meal3_mpRuleMeal = me.lookupReference('meal3Form').getValues();
		
		//Get weekly Meal 1
		var weeklyMeal1_mpRuleMeal = me.lookupReference('weeklyMeal1Form').getValues();
		//Get weekly Meal 1
		var weeklyMeal2_mpRuleMeal = me.lookupReference('weeklyMeal2Form').getValues();
		//Get weekly Meal 1
		var weeklyMeal3_mpRuleMeal = me.lookupReference('weeklyMeal3Form').getValues();
		

		// creating mpRuleMeal list
		var mpRuleMealDtoList = [];
		mpRuleMealDtoList.push(meal1_mpRuleMeal);
		mpRuleMealDtoList.push(meal2_mpRuleMeal);
		mpRuleMealDtoList.push(meal3_mpRuleMeal);
		mpRuleMealDtoList.push(weeklyMeal1_mpRuleMeal);
		mpRuleMealDtoList.push(weeklyMeal2_mpRuleMeal);
		mpRuleMealDtoList.push(weeklyMeal3_mpRuleMeal);
		

		mpRuleDetail.mpRuleHeaderDetailDtoList = mpRuleMealDtoList;
		mpRule.mpRuleHeaderDto = mpRuleDetail;
		me.formFieldValues = mpRule;
		return mpRule;

	},

	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		me.formFieldValues = me.prepareRequestObject();
		// get the form values
		var copyRuleName = me.lookupReference('mpNameField').getValue();
		if (copyRuleName.length > 40) {
			copyRuleName = copyRuleName.substring(0, 38) + " - Copy";
		} else {
			copyRuleName = copyRuleName + " - Copy";
		}
		me.formFieldValues.mpName = copyRuleName;
		me.formFieldValues.mpRuleId = null;
		me.formFieldValues.mpRuleHeaderDto.mpRuleDetailId = null;
		me.formFieldValues.mpRuleHeaderDto.mpRuleId = null;
		var mpRuleMealDtoList = me.formFieldValues.mpRuleHeaderDto.mpRuleHeaderDetailDtoList;
		// if(me.mpRuleDetailId != null){
		for (var i = 0; i < mpRuleMealDtoList.length; i++ ) {
			mpRuleMealDtoList[i].mpRuleMealId = null;
			mpRuleMealDtoList[i].mpRuleDetailId = null;
		}
		// }
		// code to copy record
		if (me.lookupReference('mpRulesForm').isValid() && me.isValidContent()) {
			me.showConfirmation('Confirm that you want to copy this row to "' + copyRuleName + '"?', 'Confirm', Helper.COPY_OPERATION, me.lookupReference('mpRulesGrid'), me.lookupReference('mpRulesForm').getForm(), me.formFieldValues);
		}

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
		if (me.currentForm.isValid() && me.isValidContent()) {
			// update the record
			if (me.formFieldValues.mpRuleId != null && me.formFieldValues.mpRuleId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},

	onClearBtnClick : function() {
		var me = this;
		me.formFieldValues = '';
		me.mpRuleId = null;
		me.currentEffectiveDate = null;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('mpRulesForm'))[0];
		// Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('mpRulesForm'))[0];

		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			// enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('mpRulesForm').reset();
	},

	isValidContent : function() {
		var me = this;
		if (parseFloat(me.lookupReference('nfMealLengthMinimum').getValue()) > parseFloat(me.lookupReference('nfMealLengthMaximum').getValue())) {
			Helper.showMessage('Error', 'Min. Meal Length cannot be more than Max. Meal Length', null, Ext.MessageBox.ERROR);
			me.lookupReference('nfMealLengthMinimum').focus();
			return false;
		}

		if ((parseFloat(me.lookupReference('txtMpBuyoutAmount').getValue()) == 0) && (parseInt(me.lookupReference('nfIntervalMinutes').getValue()) == 0)) {
			Helper.showMessage('Error', 'First or Only Interval must be greater than zero', null, Ext.MessageBox.ERROR);
			me.lookupReference('nfIntervalMinutes').focus();
			return false;
		}

		if ((parseFloat(me.lookupReference('txtMpBuyoutAmount').getValue()) == 0) && (parseInt(me.lookupReference('nfMeal1Intervals').getValue()) == 0)) {
			Helper.showMessage('Error', 'Meal 1 Interval must be greater than zero', null, Ext.MessageBox.ERROR);
			me.lookupReference('nfMeal1Intervals').focus();
			return false;
		}

		if ((me.lookupReference('cbMealNdInGoldTime').getValue() == 1 || me.lookupReference('cbMealsNd').getValue() == 1) && (me.lookupReference('cbSubtractMealInGoldTime').getValue() == 1)) {
			Helper.showMessage('Error', 'Subtract Meal cannot be selected when either ND option is also selected', null, Ext.MessageBox.ERROR);
			return false;
		}

		return true;
	}
});
