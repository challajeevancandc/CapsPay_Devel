/**
 * Project - Copy TimeCards window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.CopyToDiffProjectWindow',
{
	extend : 'Ext.window.Window',
	requires : [
			'CapsPay.view.mainview.project.batches.CopyToDiffProjectWindowController',
			'CapsPay.view.mainview.project.batches.CopyToDiffProjectWindowModel' ],
	controller : 'project-batches-copytodiffprojectwindow-viewctrl',
	viewModel : {
		type : 'project-batches-copytodiffprojectwindow-viewmodel'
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
		reference : 'copyToDiffProjectWindowForm',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			margin : '10 0 10 0'
		},
		items : [
				{
					xtype : 'label',
					text : '',
					reference : 'dspSelectedTimecardMsg'
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Target batch',
					valueField : 'batchId',
					displayField : 'batchDescription',
					queryMode : 'local',
					forceSelection : true,
					anchor : '90%',
					listConfig : {
						minWidth : 350
					},
					bind : {
						store : '{targetedBatchComboList}'
					},
					reference : 'targetBatch',
					name : 'batchIdTo'
				},
				{
					xtype : 'label',
					text : '',
					reference : 'dspBatchTypeMsg'
				}, {
					xtype : 'fieldcontainer',
					layout : {
						type : 'hbox',
						pack : 'center'
					},
					items : [/*
								 * { xtype : 'tbfill' },
								 */{
						xtype : 'button',
						text : 'Copy',
						handler : 'onCopyBtnClick'
					}, {
						xtype : 'button',
						text : 'Cancel',
						margin : '0 0 0 20',
						handler : 'onCancelBtnClick'
					} ]
				}, {
					xtype : 'label',
					text : '',
					reference : 'dspBottomMessage'
				} ]
	}

	]
});