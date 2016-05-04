/**
 * Pay Type Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow', {
	extend : 'Ext.window.Window',
	requires : [ 'Ext.toolbar.Paging',
	             'Ext.grid.Panel',
	             'Ext.window.Window',
	             'CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindowController',
	             'CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindowModel'],
	controller : 'timecard-paytypesearch-viewctrl',
	viewModel : {
		type : 'timecard-paytypesearch-viewmodel'
	},
	modal : true,
	autoShow : true,
	width : 500,
	height : 500,
	closable : true,
	title : 'Pay Type Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
	        	xtype : 'panel',
	        	bodyPadding : '5 5 5 5',
	        	height : 45,
	        	layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'payType',
					displayField : 'description',
					reference : 'payTypeSearchCombo',
					queryMode : 'local',
					forceSelection : true,
					value : 'pay_type',
					bind : {
						store : '{payTypeComboList}'
					},
					listeners :{
						select : 'onPayTypeSelect'
					}
				}, {
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'payTypeTextField',
					width : '100%',
					maxWidth : 100,
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					xtype : 'button',
					text : 'Submit',
					margin : '0 0 0 10',
					listeners : {
						click : 'onSubmitBtnClick'
					}
				} ]
	        } , {
		xtype : 'grid',
		reference : 'payTypeSearchGrid',
		flex : 1,
		autoScroll : true,
		title : 'Search Results',
		columns : [ {
			text : 'Pay Type',
			dataIndex : 'payType',
			minWidth : 150,
			flex : 1
		}, {
			text : 'Description',
			dataIndex : 'description',
			flex : 1,
			minWidth : 150
		}] ,
		bind : {
			store : '{payTypeSearchList}'
		},
		listeners : {
			itemclick : 'onPayTypeRecordSelect'
		}
	}
	]
});