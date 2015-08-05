/**
 * Admin's rules - Prod Fee Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-prodfeeassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
