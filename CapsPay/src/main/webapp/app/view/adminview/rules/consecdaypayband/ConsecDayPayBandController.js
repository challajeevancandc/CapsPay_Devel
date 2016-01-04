/**
 * Consec Day Pay Band view controller
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-consecdaypayband-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.model.rules.ConsecDayPayBandDetail'],
	formFieldValues : '',
	consecutiveDayRuleId : null,
	currentEffectiveDate : null,
	
	onEffectiveDateSelect : function(combo, record, eOpts) {
		var me = this;
		Helper.showProgressWin('Loading...','Please wait...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchConsecDayPayBandDetail(me.consecutiveDayPayBandId, record.get('effectiveDate').toString());
		me.currentEffectiveDate = record.get('effectiveDate'); // Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			// store consecutiveDayPayBandId
			me.consecutiveDayPayBandId = selectedRecord.get('consecutiveDayPayBandId');
			//Getting the current form object
			me.currentForm = me.lookupReference('consecDayPayBandForm');
			// load record in form
			me.currentForm.reset();
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			
			//Load effective dated rows combo store
			var consecDayPayBandEfectiveDateComboStore = me.getStore('consecDayPayBandEfectiveDateComboList');
			consecDayPayBandEfectiveDateComboStore.getProxy().setExtraParams({
				consecutiveDayPayBandId : selectedRecord.get('consecutiveDayPayBandId')
			});
			consecDayPayBandEfectiveDateComboStore.load(function(records,operation,success) {
				if (success) {
					if (records.length > 0) {
						//load consecutive day rule detail
						me.fetchConsecDayPayBandDetail(selectedRecord.get('consecutiveDayPayBandId'),null);
					}
				}
			});
			
			
		}
	},
	
	fetchConsecDayPayBandDetail : function(consecutiveDayPayBandId , effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate ==  null) {
			 paramsObject = {
					 'consecutiveDayPayBandId' : consecutiveDayPayBandId
					};
		} else {
			 paramsObject =	{
				 'consecutiveDayPayBandId' : consecutiveDayPayBandId,
				 'effectiveDate' : effectiveDate
				};
		}
		var consecDayPayBandDetailStore = Helper.getStoreObject('consecDayPayBandController/getConsecDayPayBandDetailList','CapsPay.model.rules.ConsecDayPayBand',paramsObject,false);
		consecDayPayBandDetailStore.load(function(records, operation,success) {
//			
			if (success) {
				Ext.MessageBox.hide();
				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
					var consecDayPayBandDetailData = records;
					if (consecDayPayBandDetailData) {
						var effectiveDate = new Date();
						//populate the consec Day pay band detail  
						for (var i = 0; i < consecDayPayBandDetailData.length; i++) {
							var consecDayPayBandDetailModel = Ext.create('CapsPay.model.rules.ConsecDayPayBandDetail');
							Ext.apply(consecDayPayBandDetailModel.data,consecDayPayBandDetailData[i].data);
							if (consecDayPayBandDetailModel.get('effectiveDate')) {
								effectiveDate = consecDayPayBandDetailModel.get('effectiveDate'); // Ext.util.Format.date(new Date(consecDayPayBandDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('effectiveDate').setValue(effectiveDate);
							if(me.lookupReference('effectiveDateList').getStore().getCount() > 0){
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							if (consecDayPayBandDetailData[i].data.bandNumber == '1' ) {
								me.lookupReference('bandNumber1Form').loadRecord(consecDayPayBandDetailModel);
							}
							else if (consecDayPayBandDetailData[i].data.bandNumber == '2' ) {
								me.lookupReference('bandNumber2Form').loadRecord(consecDayPayBandDetailModel);
							}
							else if (consecDayPayBandDetailData[i].data.bandNumber == '3' ) {
								me.lookupReference('bandNumber3Form').loadRecord(consecDayPayBandDetailModel);
							}
							else if (consecDayPayBandDetailData[i].data.bandNumber == '4' ) {
								me.lookupReference('bandNumber4Form').loadRecord(consecDayPayBandDetailModel);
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
		if (me.currentForm.isValid()) {
			if (me.formFieldValues.consecutiveDayPayBandId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information','That effective date already exist - select it from the drop-down before making changes',null,Ext.MessageBox.INFO);
					} else { // create new effective date
						//me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.consecutiveDayPayBandId);
					}
				} else { // update record
					me.save(me);
				}
			}
			else { //new record 
				me.getConfirmation('Do you want to create a new effective-dated row?','Confirm' , me.formFieldValues.consecutiveDayPayBandId);
			}
		}
	},
	
	//Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, consecutiveDayPayBandId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//submiting the record
					if(consecutiveDayPayBandId != '' && consecutiveDayPayBandId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if(consecutiveDayPayBandId != '' && consecutiveDayPayBandId != undefined){
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	updateDetailId : function(formValues , isNewRecordWithSameConsecDayPayBandId) {
		if (isNewRecordWithSameConsecDayPayBandId) {
			var consecDayPayBandDetailList = formValues.consecDayPayBandDetailDto;
			for (var i = 0 ; i < consecDayPayBandDetailList.length ; i++) {
				consecDayPayBandDetailList[i].consecutiveDayPayBandDetailId = null;
			} 
		}
		return formValues;
	},
	
	
	prepareRequestObject : function() {
		var me = this;
		me.currentForm = me.lookupReference('consecDayPayBandForm');
		me.currentGrid = me.lookupReference('consecDayPayBandGrid');
		var consecDayPayBandDetail = me.lookupReference('consecDayPayBandInfoForm').getValues();
		var effectiveDate = me.lookupReference('effectiveDate').getRawValue();
		//get band number 1 detail
		var band1Detail = me.lookupReference('bandNumber1Form').getValues();
		band1Detail.effectiveDate = effectiveDate;
		//get band number 2 detail
		var band2Detail = me.lookupReference('bandNumber2Form').getValues();
		band2Detail.effectiveDate = effectiveDate;
		//get band number 3 detail
		var band3Detail = me.lookupReference('bandNumber3Form').getValues();
		band3Detail.effectiveDate = effectiveDate;
		//get band number 4 detail
		var band4Detail = me.lookupReference('bandNumber4Form').getValues();
		band4Detail.effectiveDate = effectiveDate;
		// creating consecutive Day pay band Detail List
		var consecDayPayBandDetailList = [];
		consecDayPayBandDetailList.push(band1Detail);
		consecDayPayBandDetailList.push(band2Detail);
		consecDayPayBandDetailList.push(band3Detail);
		consecDayPayBandDetailList.push(band4Detail);
		consecDayPayBandDetail.consecDayPayBandDetailDto = consecDayPayBandDetailList;
		me.formFieldValues = consecDayPayBandDetail;
		return me.formFieldValues;
	},
	
	/* function to provide the duplicate functionality */
	onDuplicateBtnClick : function(btn) {
		var me = this;
		// prepare request object
		me.formFieldValues = me.prepareRequestObject();
		//get the form values
		var copyPayBandName = me.lookupReference('payBandNameField').getValue()+ " - Copy";
		me.formFieldValues.payBandName = copyPayBandName;
		me.formFieldValues.consecutiveDayPayBandId = null;
		var consecDayPayBandDetailList = me.formFieldValues.consecDayPayBandDetailDto;
		//if (me.consecutiveDayPayBandDetailId != null) {
			for (var i = 0 ; i < consecDayPayBandDetailList.length ; i++) {
				consecDayPayBandDetailList[i].consecutiveDayPayBandId = null;
				consecDayPayBandDetailList[i].consecutiveDayPayBandDetailId = null;
			} 
		//}
		// code to copy record
			if (me.lookupReference('consecDayPayBandForm').isValid()) {
				me.showConfirmation('Confirm that you want to copy this row to "'+ copyPayBandName + '"?', 'Confirm',Helper.COPY_OPERATION,
						me.lookupReference('consecDayPayBandGrid'),me.lookupReference('consecDayPayBandForm').getForm(), me.formFieldValues);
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
	
	save : function(controller) {
		var me = controller;
		if (me.currentForm.isValid()) {
			// update the record
			if (me.formFieldValues.consecutiveDayPayBandId != null && me.formFieldValues.consecutiveDayPayBandId != '') { 
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false);
			}
			
			// clear the effective date combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	onClearBtnClick : function() {
		var me = this;
		me.formFieldValues = '';
		me.consecutiveDayRuleId = null;
		me.currentEffectiveDate = null;
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('consecDayPayBandForm'))[0];
		//Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('consecDayPayBandForm'))[0];
		
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			//enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('consecDayPayBandForm').reset();
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.reloadGrid(me.lookupReference('consecDayPayBandGrid'), me.lookupReference('consecDayPayBandForm'));
	}
});
