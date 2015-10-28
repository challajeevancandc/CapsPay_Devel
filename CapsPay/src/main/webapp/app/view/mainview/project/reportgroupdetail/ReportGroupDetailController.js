/**
 * Project - Report Group Detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ReportGroupDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.project-reportgroupdetail-viewctrl',
	
	onResetDefaultBtnClick : function(btn) {
		// write code for Copy TimeCards
		var me = this;
		Helper.showConfirmation(
				'Are you sure you want to reset this row?',
				'Confirm', me.payout);
	}
	
});
