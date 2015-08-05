/**
 * view controller of EmployeeWorkedByState view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByStateController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-employeeworkedbystate-viewctrl',

	onSelectConsolidateBy : function(){
		Helper.showMsg("Error","You must eneter either SSN or a check number or a batch number.",Ext.MessageBox.INFO);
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
		
	}
});
