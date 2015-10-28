/**
 * Admin's rules - Fringe Rule view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerule.FringeRuleController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringerule-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
