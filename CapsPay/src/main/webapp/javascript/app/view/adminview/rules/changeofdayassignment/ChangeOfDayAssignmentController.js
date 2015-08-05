/**
 * Admin's rules - Change Of Day Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofdayassignment.ChangeOfDayAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-changeofdayassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
