/**
 * Eor Employee Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.voidadjustments.EorEmployeeSearchWin', {
	extend : 'Ext.window.Window',
	requires:['CapsPay.view.mainview.eor.voidadjustments.VoidAdjustmentsModel'],
	viewModel:{
		type :'eor-voidadjustments-viewmodel'
	},
	layout : 'border',
	modal : true,
	autoShow : true,
	staticStoreData : null,
	width : 800,
	height : 500,
	title : 'Eor Employee Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		items : [
				{
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'empSearch',
					displayField : 'empSearchParam',
					reference : 'empSearchCmb',
					value : 'SSN',
					queryMode : 'local',
					forceSelection : true,
					width : '100%',
					margin : '5 0 5 5',
					maxWidth : 250,
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{empSearchComboList}'
					},
					name : '',
					listeners : {
						select : 'onEmpSearchComboSelect'
					}
				},
				{
					// width :
					// 100,
					xtype : 'textfield',
					margin : '5 0 5 10',
					reference : 'txtSSN',
					width : '100%',
					maxWidth : 100,
					name : '',
					plugins : [ new CapsPay.util.InputTextMask(
							'999-99-9999') ]
				},
				{
					columnWidth : .01,
					xtype : 'textfield',
					margin : '5 0 5 5',
					reference : 'txtEmployee',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				},
				{
					columnWidth : .01,
					xtype : 'textfield',
					margin : '5 0 5 5',
					reference : 'txtEmployee1',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, {
					xtype : 'button',
					margin : '5 0 5 5',
					text : 'Submit'
				} ]
	}, {
		xtype : 'grid',
		flex : 1,
		
		autoScroll : true,
		title : 'Search Results',
		columns : [ {
			text : 'ipeoremployee',
			dataIndex : 'ipeoremployee',
			minWidth : 150,
			hidden:true
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			flex : 1,
			minWidth : 150
		},{
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150
		},{
			text : 'SSN',
			dataIndex : 'ssn',
			minWidth : 60
		},{
			text : 'Employee Type',
			dataIndex : 'employeeType',
			minWidth : 100
		},{
			text : 'State',
			dataIndex : 'state',
			minWidth : 60
		},{
			text : 'Phone',
			dataIndex : 'phone',
			minWidth : 60
		},{
			text : 'Corporation',
			dataIndex : 'corporation',
			minWidth : 90
		} ]
	/*,
		bind : {
			store : '{vendorSearchList}'
		}*/
	}

	]
});