/**
 * Main's eor - EorEmployee details view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-eoremployee-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : ['CapsPay.view.mainview.eor.eoremployee.VendorSearchWin',
	            'CapsPay.view.mainview.eor.eoremployee.AgentSearchWin'],
	
	onFindVendorBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.eor.eoremployee.VendorSearchWin');
    },
    
    onFindAgentBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.eor.eoremployee.AgentSearchWin');
    },
    
	onEmpSearchComboSelect : function(cmb, record, eOpts) {

		var empSerch = cmb.getValue();
		
		if (empSerch == 'SSN') {
			this.lookupReference('ssnTxt').show();
			this.lookupReference('employeeTxt').hide();
			this.lookupReference('employeeTxt1').hide();
		}
		else if (empSerch == 'SSN4LastName') {
			this.lookupReference('ssnTxt').show();
			this.lookupReference('employeeTxt').show();
			this.lookupReference('employeeTxt1').hide();
		}
		else if (empSerch == 'Names') {
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('employeeTxt').show();
			this.lookupReference('employeeTxt1').show();
		}
		else if (empSerch == 'idEmployee' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('employeeTxt').show();
			this.lookupReference('employeeTxt1').hide();
		}
		
	},
    
	onGarnishTypeComboSelect : function(cmb, record, eOpts) {

		var garnishType = cmb.getValue();
		if (garnishType == 'IRS_LEVY') {
			this.lookupReference('rfIRSLevy').show();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();	
		}
		else if (garnishType == 'CHILD_SUPPORT') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').show();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		}
		else if (garnishType == 'BANKRUPTCY') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').show();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		}
		else if (garnishType == 'STATE') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').show();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		}
		else if (garnishType == 'OTHER' || garnishType == 'OTHER_IRS' || garnishType == 'OTHER_STATE') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').show();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').hide();
		}
		else if (garnishType == 'CREDIT') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').show();
			this.lookupReference('rfSpousalSupport').hide();
		}
		else if (garnishType == 'SPOUSAL_SUPPORT') {
			this.lookupReference('rfIRSLevy').hide();
			this.lookupReference('rfChildSupport').hide();
			this.lookupReference('rfBankruptcy').hide();
			this.lookupReference('rfState').hide();
			this.lookupReference('rfOther').hide();
			this.lookupReference('rfCredit').hide();
			this.lookupReference('rfSpousalSupport').show();
		}
	}


});
