/**
 * Main's inquiry - Payroll History viewcontroller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.payrollhistory.PayrollHistoryController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.inquiry-payrollhistory-viewctrl',
	requires:['CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin','CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo'],
	onEmpSearchComboSelect : function(cmb, record, eOpts) {
		var empSerch = cmb.getValue();
		
		if (empSerch == 'SSN') {
			this.lookupReference('txtSSN').show();
			this.lookupReference('txtEmployee').hide();
			this.lookupReference('txtEmployee1').hide();
		}
		else if (empSerch == 'SSN4LastName') {
			this.lookupReference('txtSSN').show();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
		}
		else if (empSerch == 'Names') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').show();
		}
		else if (empSerch == 'idEmployee' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
		}
		
	},
	onW4InfoBtnClick : function(btn){
		//Write code here for w4 info
		Ext.create('CapsPay.view.mainview.inquiry.payrollhistory.W4InfoWin');
	},
	onEFTInfoBtnClick : function(btn){
		//Write code here for EFT info
		Ext.create('CapsPay.view.mainview.inquiry.payrollhistory.EFTInfo');
	},
	onClearBtnClick : function(btn){
		//reset the north region form
		this.lookupReference('northEmpSearchForm').reset();
	},
	onCheckInquiryBtnClick : function(btn){
		//Write code here for CheckInquiry
		//Open timecards screen if not opened on close
		Helper.showScreen("Employee Check","Employee Check", "table-icon",'inquiry-employeecheck',this);
	}
});
