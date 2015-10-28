/**
 * Eor - Void / Adjustments form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustments.VoidAdjustmentsForm', {
	extend : 'CapsPay.view.common.CustomForm',
//	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'eor-voidadjustmentsform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	isResetDefaultBtn : true,
	isDeleteBtn : false,
	layout : {
		type : 'anchor'
	},
	defaults : {
		labelWidth : 140,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]

});