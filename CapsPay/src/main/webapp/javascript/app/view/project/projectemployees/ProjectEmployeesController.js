/**
 * Main's project - Project Employees view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.project.projectemployees.ProjectEmployeesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployees-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.project.projectemployees.LookupEmployeeWin', 'CapsPay.view.project.projectemployees.ExpenseWin'],
	onLookupEmployeeBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.project.projectemployees.LookupEmployeeWin');
    },
    
    onReimbursementsBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.project.projectemployees.ExpenseWin');
    }

});
