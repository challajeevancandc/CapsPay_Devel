/**
 * Admin's rules - Sick Time Accrual Rules view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimeaccrualrules.SickTimeAccrualRulesController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-sicktimeaccrualrules-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference('sickTimeAccrualRulesForm');
		this.currentGrid = this.lookupReference('sickTimeAccrualRulesGrid');
		var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
		
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
	}

});
