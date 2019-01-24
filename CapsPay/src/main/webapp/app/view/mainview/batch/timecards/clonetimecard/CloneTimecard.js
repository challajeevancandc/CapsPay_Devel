/**
 * Clone TC setup
 * 
 * @author svangara
 * 
 */

Ext.define('CapsPay.view.mainview.batch.timecards.clonetimecard.CloneTimecard', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.batch.timecards.clonetimecard.CloneTimecardController', 'CapsPay.view.mainview.batch.timecards.clonetimecard.CloneTimecardModel'],
	controller : 'clonetimecard-viewctrl',
	viewModel : {
		type : 'clonetimecard-viewmodel'
	},
	xtype : 'clonetimecard',
	gridReference : 'cloneTimecardWindow',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 300,
	height : 350,
	title : 'Clone Timecard',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'grid',
		reference : 'cloneTimecardGrid',
		flex : 1,
		autoScroll : true,
        dockedItems: [{
            xtype: 'toolbar',
            items: [{
            	xtype : 'textfield',
            	fieldLabel : 'SSN',
            	maxWidth : 150,
            	labelWidth : 40,
				maskType : 'ssn',
				maskRe : /[+0-9]/,
				reference : 'txtSSN',
				listeners : {
					specialkey : 'onEnterKeyPressed'
				}
            },{
                iconCls: 'add-icon',
                text: 'Add',
                handler: 'onAddClick'
            }]
        }, {
            weight: 1,
            xtype: 'toolbar',
            dock: 'bottom',
            ui: 'footer',
            items: ['->', {
                iconCls: 'unions-icon',
                text: 'Clone',
                handler: 'onCloneBtnClick'
            }]
        }],
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			sortable : false,
			minWidth : 100
		}, {
			xtype : 'actioncolumn',
			width : 30,
			margin : '0 5 0 0',
			iconCls: 'x-fa fa-times',
			listeners : {
				click : 'deleteEntry'
			}
		}],
		store : {
			model : 'CapsPay.model.timecard.CloneTimecard'
		}
	}]
});