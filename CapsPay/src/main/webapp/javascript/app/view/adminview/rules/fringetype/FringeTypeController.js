/**
 * Admin's rules - Fringe Type view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringetype.FringeTypeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-fringetype-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
