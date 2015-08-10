/**
 * Main's project - Project Employees view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployees.ProjectEmployeesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployees-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.mainview.project.projectemployees.LookupEmployeeWin', 'CapsPay.view.mainview.project.projectemployees.ExpenseWin'],
	onLookupEmployeeBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.project.projectemployees.LookupEmployeeWin');
    },
    
    onReimbursementsBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.project.projectemployees.ExpenseWin');
    },
    
    onClientEmpBtnClick : function(btn){
		//Write code here for Client Emp
		Helper.showScreen("Client Employees","Client Employees", "table-icon",'client-clientemployees',this);
	}

});
