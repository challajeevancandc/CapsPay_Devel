/**
 * Project - Copy TimeCards window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.CopyTimeCardsWin',
{
	extend : 'Ext.window.Window',
requires : [
		'CapsPay.view.mainview.project.batches.PopupWinController',
		'CapsPay.view.mainview.project.batches.CopyTimeCardsWinModel' ],
controller : 'project-popupwin-viewctrl',
viewModel : {
	type : 'project-copytimecardswin-viewmodel'
},
modal : true,
autoShow : true,
width : 550,
height : 270,
title : 'Copy Timecards',
layout : {
	type : 'vbox',
	align : 'stretch',
	pack : 'start'
},
items : [ {
	xtype : 'form',
	border : false,
	reference : 'copyTimecardsWinForm',
	bodyPadding : 5,
	defaults : {
		labelSeparator : '',
		margin : '10 0 10 0'
	},
	items : [
			{
				xtype : 'label',
				text : 'You have selected to copy all timecards from batch (number) to a batch in another project',
				reference : 'dspNoOfSelectedTimecard'
			},
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Target batch',
				valueField : 'id',
				displayField : 'value',
				queryMode : 'local',
				anchor : '90%',
				listConfig : {
					minWidth : 300
				},
				bind : {
					store : '{targetedBatchList}'
				}
			},
			{
				xtype : 'label',
				text : 'The drop-down list shows open `internal-only` batches in other projects (& clients) with the same batch-type, location, and work state date as this batch.',
				reference : 'dspBatchTypeOfTimecard'
			},
			{
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					pack:'center'
				},
				items : [/* {
					xtype : 'tbfill'
				},*/ {
					xtype : 'button',
					text : 'Copy',
					handler : 'onCopyBtnClick'
				}, {
					xtype : 'button',
					text : 'Cancel',
					margin : '0 0 0 20',
					handler : 'onCancelBtnClick'
				} ]
			},
			{
				xtype : 'label',
				text : "When you click 'Copy', all the cards in batch (number) will be moved to the selected batch"
				} ]
	}

	]
});