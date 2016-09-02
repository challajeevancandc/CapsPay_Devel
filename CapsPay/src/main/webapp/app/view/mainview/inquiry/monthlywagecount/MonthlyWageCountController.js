/**
 * view controller of MonthlyWageCount view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.inquiry-monthlywagecount-viewctrl',
	onWorkDateChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		if (!field.getValue()) {
			me.lookupReference('workEndDate').setDisabled(false);
			me.lookupReference('workStartDate').setDisabled(false);
			me.lookupReference('workStartDate').setValue(new Date());
			me.lookupReference('workEndDate').setValue(new Date());
		} else {
			me.lookupReference('workEndDate').setDisabled(true);
			me.lookupReference('workStartDate').setDisabled(true);
			me.lookupReference('workStartDate').setValue('');
			me.lookupReference('workEndDate').setValue('');
		}
	},
	onCheckDateChange : function(field, newVal, oldVal, eOpts) {
		var me = this;
		if (!field.getValue()) {
			me.lookupReference('checkDateFrom').setDisabled(false);
			me.lookupReference('checkDateTo').setDisabled(false);
			me.lookupReference('checkDateFrom').setValue(new Date());
			me.lookupReference('checkDateTo').setValue(new Date());
		} else {
			me.lookupReference('checkDateFrom').setDisabled(true);
			me.lookupReference('checkDateTo').setDisabled(true);
			me.lookupReference('checkDateFrom').setValue('');
			me.lookupReference('checkDateTo').setValue('');
		}
	},
	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('monthlyWageDateSearchForm').reset();
		me.fetchMonthlyWageCountList();
		/*
		 * me.lookupReference('cbAllCheckDates').setValue(false); me.lookupReference('cbAllWorkDates').setValue(false); me.lookupReference('workEndDate').setDisabled(true); me.lookupReference('workStartDate').setDisabled(true); me.lookupReference('checkDateFrom').setDisabled(true);
		 * me.lookupReference('checkDateTo').setDisabled(true); me.lookupReference('checkDateFrom').setValue(''); me.lookupReference('checkDateTo').setValue(''); me.lookupReference('workStartDate').setValue(''); me.lookupReference('workEndDate').setValue('');
		 */
	},
	
	onCSVBtnClick : function() {
		var me = this;
		var isAllWorkDates = me.lookupReference('cbAllWorkDates').getValue();
		var isAllCheckDates = me.lookupReference('cbAllCheckDates').getValue();
		var checkDateTo = me.lookupReference('checkDateTo').getValue();
		var checkDateFrom = me.lookupReference('checkDateFrom').getValue();
		var workStartDate = me.lookupReference('workStartDate').getValue();
		var workEndDate = me.lookupReference('workEndDate').getValue();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();

		me.currentForm = me.lookupReference('monthlyWageDateSearchForm');
		if (me.lookupReference('monthlyWageCountGrid').getStore().data.length > 0) {
			var paramsObject = {
					eorId : eorId,
					isAllWorkDates : isAllWorkDates == false ? 0 : 1,
					isAllCheckDates : isAllCheckDates == false ? 0 : 1,
					checkDateFrom : checkDateFrom == undefined || checkDateFrom == '' ? '' : Ext.util.Format.date(checkDateFrom, 'm-d-Y'),
					checkDateTo : checkDateTo == undefined ||  checkDateTo == '' ? '' : Ext.util.Format.date(checkDateTo, 'm-d-Y'),
					workStartDate : workStartDate == undefined || workStartDate == '' ? '' : Ext.util.Format.date(workStartDate, 'm-d-Y'),
					workEndDate : workEndDate == undefined || workEndDate == '' ? '' : Ext.util.Format.date(workEndDate, 'm-d-Y')
				};
			me.sendAjaxRequestforMonthlyWageCount('monthlyWageCountController/getMonthlyWageCountListCsv', paramsObject);
		} else {
			Helper.showMessage('Error', 'There are no rows to export.', null, Ext.MessageBox.ERROR);
		}
	},
	
	sendAjaxRequestforMonthlyWageCount : function(serviceUrl, paramsObject) {
		window.open(serviceUrl + "?eorId=" + paramsObject.eorId + "&isAllWorkDates=" + paramsObject.isAllWorkDates + "&isAllCheckDates=" + paramsObject.isAllCheckDates
				+ "&checkDateFrom=" + paramsObject.checkDateFrom + "&checkDateTo=" + paramsObject.checkDateTo + "&workStartDate=" + paramsObject.workStartDate + "&workEndDate=" + paramsObject.workEndDate, "_blank");
		return;
	},
	
	onSearchBtnClick : function(btn) {
		var me = this;
		me.fetchMonthlyWageCountList();
	},
	fetchMonthlyWageCountList : function() {
		var me = this;
		var isAllWorkDates = me.lookupReference('cbAllWorkDates').getValue();
		var isAllCheckDates = me.lookupReference('cbAllCheckDates').getValue();
		var checkDateTo = me.lookupReference('checkDateTo').getValue();
		var checkDateFrom = me.lookupReference('checkDateFrom').getValue();
		var workStartDate = me.lookupReference('workStartDate').getValue();
		var workEndDate = me.lookupReference('workEndDate').getValue();
		var monthlyWageCountListStore = me.getStore('monthlyWageCountList');
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();

		me.currentForm = me.lookupReference('monthlyWageDateSearchForm');
		if (me.currentForm.isValid()) {
			monthlyWageCountListStore.getProxy().setExtraParams({
				'eorId' : eorId,
				'isAllWorkDates' : isAllWorkDates == false ? 0 : 1,
				'isAllCheckDates' : isAllCheckDates == false ? 0 : 1,
				'checkDateFrom' : checkDateFrom == '' ? null : checkDateFrom,
				'checkDateTo' : checkDateTo == '' ? null : checkDateTo,
				'workStartDate' : workStartDate == '' ? null : workStartDate,
				'workEndDate' : workEndDate == '' ? null : workEndDate
			});
			monthlyWageCountListStore.load();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {

	}
});
