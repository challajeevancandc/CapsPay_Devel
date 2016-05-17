/**
 * Batch - Move Timecard window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindow',
{
	extend : 'Ext.window.Window',
	requires : [
			'CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindowController',
			'CapsPay.view.mainview.batch.timecards.movetimecards.MoveTimecardWindowModel' ],
	controller : 'batch-movetimecardwindow-viewctrl',
	viewModel : {
		type : 'batch-movetimecardwindow-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 400,
	height : 250,
	title : 'Move Timecards',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'moveTimecardWinForm',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			margin : '10 0 10 0'
		},
		items : [
				{
					xtype : 'label',
					text : '',
					reference : 'dspNoOfSelectedTimecard'
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Target batch',
					valueField : 'batchId',
					displayField : 'batchDescription',
					queryMode : 'local',
					anchor : '90%',
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{targetedBatchComboList}'
					},
					name : 'targetBatchId',
					reference : 'targetBatchCombo'
				},
				{
					xtype : 'label',
					text : '',
					reference : 'dspBatchTypeOfTimecard'
				},
				{
					xtype : 'fieldcontainer',
					layout : 'hbox',
					items : [ {
						xtype : 'tbfill'
					}, {
						xtype : 'button',
						text : 'Move',
						handler : 'onMoveTCBtnClick'
					}, {
						xtype : 'button',
						text : 'Cancel',
						margin : '0 0 0 20',
						handler : 'onMoveTCCancelBtnClick'
					} ]
				},
				{
					xtype : 'label',
					text : "When you click 'Move', the selected cards will be moved to the selected batch"
				} ]
	}

	]
});