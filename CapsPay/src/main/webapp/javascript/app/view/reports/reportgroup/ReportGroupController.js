/**
 * Reports - Report Group  ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.reports.reportgroup.ReportGroupController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.reports-reportgroup-viewctrl'
});
