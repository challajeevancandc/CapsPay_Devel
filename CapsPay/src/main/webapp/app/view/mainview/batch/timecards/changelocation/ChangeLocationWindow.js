/**
 * Batch - Timecard Change Location window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindow',
{
	extend : 'Ext.window.Window',
	requires : [
			'CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindowController',
			'CapsPay.view.mainview.batch.timecards.changelocation.ChangeLocationWindowModel' ],
	controller : 'batch-changelocationwindow-viewctrl',
	viewModel : {
		type : 'batch-changelocationwindow-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 400,
	height : 250,
	title : 'Change the Location on Timecards',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'changeLocationInTimecardsWinForm',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			margin : '10 0 10 0'
		},
		items : [
				{
					xtype : 'label',
					text : '',
					reference : 'dspNoOfSelectedTimecardToChangeLocation'
				},
				{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Project Location',
					valueField : 'locationId',
					displayField : 'locationCode',
					queryMode : 'local',
					anchor : '90%',
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{targetedLocationComboList}'
					},
					name : 'targetLocationId',
					reference : 'targetLocationCombo'
				},
				{
					xtype : 'label',
					text : 'The drop-down list shows the current project locations.'
				},
				{
					xtype : 'fieldcontainer',
					layout : 'hbox',
					items : [ {
						xtype : 'tbfill'
					}, {
						xtype : 'button',
						text : 'Change Locations',
						handler : 'onChangeLocationBtnClick'
					}, {
						xtype : 'button',
						text : 'Cancel',
						margin : '0 0 0 20',
						handler : 'onChangeLocationCancelBtnClick'
					} ]
				},
				{
					xtype : 'label',
					html : "When you click 'Change Locations', all locations on the selected cards will be changed to the selected location.<br>WARNING : This can not be undone."
				} ]
	}

	]
});