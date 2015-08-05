/**
 * Admin's rules - Night Premium view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremium.NightPremiumController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-nightpremium-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
