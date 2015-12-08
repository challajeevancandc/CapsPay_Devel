/**
 * Main's project - Project Employees view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.mainview.project.projectemployee.LookupEmployeeWin', 'CapsPay.view.mainview.project.projectemployee.ExpenseWin'],
	
	onProjectEmployeeViewRender : function() {
    	var me = this;
    	var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var store = me.getStore('projectEmployeesList');
		// load project combo based on client selection header combo
		if (projectCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'projectEmployeeId' : 0
			});
			store.load();
		}
    },
    
	onLookupEmployeeBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.project.projectemployee.LookupEmployeeWin');
    },
    
    onReimbursementsBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.project.projectemployee.ExpenseWin');
    },
    
    onClientEmpBtnClick : function(btn){
		//Write code here for Client Emp
		Helper.showScreen("Client Employees","Client Employees", "table-icon",'client-clientemployee',this);
	},
    
    onEOREmpBtnClick : function(btn) {
		var me = this;
		Helper.showScreen("EOR Employee ","EOR Employee ", "table-icon",'eor-eoremployee', me);
	}

});
