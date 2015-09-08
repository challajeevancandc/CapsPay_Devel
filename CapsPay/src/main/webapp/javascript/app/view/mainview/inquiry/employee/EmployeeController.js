/**
 * view controller of Employee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employee.EmployeeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-employee-viewctrl',
	onWorkStartDateChange : function(field,newVal,oldVal,eOpts){
		this.enableDateField(field,'fromWorkStartDate','toWorkStartDate');
	},
	onCheckDateChange : function(field,newVal,oldVal,eOpts){
		this.enableDateField(field,'fromCheckDate','toCheckDate');
	},
	enableDateField : function(field,fromRef,toRef){
		if(!field.getValue()){
			this.lookupReference(fromRef).setValue(new Date());
    		this.lookupReference(toRef).setValue(new Date());
		}else{
			this.lookupReference(fromRef).setValue('');
    		this.lookupReference(toRef).setValue('');
		}
	},
	onClearBtnClick : function(btn){
		this.lookupReference('employeeForm').reset();
	},
	onSearchBtnClick : function(btn){
		
	},
	onCSVBtnClick : function(btn){
		
	},
	onSelectConsolidateBy : function(){
		Helper.showMessage("Error","You must eneter either SSN or a check number or a batch number.",Ext.MessageBox.INFO);
    },
    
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
		
	}
});
