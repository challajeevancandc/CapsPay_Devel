/**
 * Main's inquiry - Payroll History viewcontroller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.inquiry-payrollhistory-viewctrl',
	requires:['CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin','CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo'],
	employeePayrollHistoryResult : null,
	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var me = this;
		var empSerch = cmb.getValue();
		if (empSerch == 'SSN') {
			me.lookupReference('txtSSN').show();
			me.lookupReference('txtEmployee').hide();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtSSN').reset();
		} else if (empSerch == 'SSN4LastName') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSerch == 'Names') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSerch == 'EmployeeId' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
		}
	},
	
	onW4InfoBtnClick : function(btn){
		//Write code here for w4 info
		var me = this;
		var w4Window = Ext.create('CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin');
		var w4Record = Ext.create('Ext.data.Model',{});
		Ext.apply(w4Record.data, me.employeePayrollHistoryResult.payrollHistoryW4Information);
		w4Window.down('#w4InfoItemId').loadRecord(w4Record);
	},
	onEFTInfoBtnClick : function(btn){
		//Write code here for EFT info
		var me = this;
		var eFTWindow =  Ext.create('CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo');
		var eftRecord = Ext.create('Ext.data.Model',{});
		Ext.apply(eftRecord.data, me.employeePayrollHistoryResult.payrollHistoryEftInformation);
		eFTWindow.down('#eftDetailItemId').loadRecord(eftRecord);
	},
	onClearBtnClick : function(btn){
		//reset the north region form
		this.lookupReference('northEmpSearchForm').reset();
	},
	onCheckInquiryBtnClick : function(btn) {
		//Write code here for CheckInquiry
		//Open timecards screen if not opened on close
		Helper.showScreen("Employee Check","Employee Check", "table-icon",'inquiry-employeecheck',this);
	},
	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			var currentForm = me.lookupReference('northEmpSearchForm').getValues();
			var paramsObject = {
					eorEmployeeId : currentForm.eorEmployeeId,
					paySheetId : 0,
					checkNumber : currentForm.checkNumber,
					isAllCheckDates : currentForm.isAllCheckDates,
					checkDateFrom : currentForm.checkDateFrom,
					checkDateTo :  currentForm.checkDateTo,
					taxYear : currentForm.yearId,
					quarter : currentForm.taxCalPeriod
			};
			me.sendAjaxRequest('payrollHistoryController/getPayrollHistoryDetails', paramsObject);
		}
	},
	sendAjaxRequest : function(serviceUrl, paramsObject){
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 120000, //120 seconds
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var result = me.employeePayrollHistoryResult = Ext.decode(response.responseText);
					me.getStore('taxDeductionList').loadData(result.payrollHistoryDeductions);
					me.getStore('localTaxList').loadData(result.payrollHistoryLocal);
					me.getStore('stateTaxList').loadData(result.payrollHistoryState);
					
					var earningRecord = Ext.create('Ext.data.Model',{});
					Ext.apply(earningRecord.data, result.payrollHistoryEarnings);
					Ext.ComponentQuery.query('inquiry-payrollhistory-earnings')[0].loadRecord(earningRecord);
					var federalRecord = Ext.create('Ext.data.Model',{});
					Ext.apply(federalRecord.data, result.payrollHistoryFedaral);
					Ext.ComponentQuery.query('inquiry-payrollhistory-federal')[0].loadRecord(federalRecord);
					var employerContributionRecord = Ext.create('Ext.data.Model',{});
					Ext.apply(employerContributionRecord.data, result.payrollHistoryEmployerContribution);
					Ext.ComponentQuery.query('inquiry-payrollhistory-federal')[0].loadRecord(employerContributionRecord);
					
					/*
					if(isReloadGrid)
						viewController.reloadGrid(currentGrid,	currentForm);
					if(message != '' && message != null) {
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
					}
				*/} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}
	
});
