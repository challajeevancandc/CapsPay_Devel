/**
 * Admin's rules - Night Premium Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumassignment.NightPremiumAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-nightpremiumassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
