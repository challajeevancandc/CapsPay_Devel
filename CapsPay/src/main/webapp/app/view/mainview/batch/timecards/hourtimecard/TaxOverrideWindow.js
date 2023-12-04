Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindow',{
	extend : 'Ext.window.Window',
	recquires : ['Ext.window.Window','CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowController', 'Ext.grid.filters.Filters',
	'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardModel','CapsPay.view.common.CustomGrid','Ext.grid.plugin.CellEditing'],
	
	controller : 'batch-taxOverridewindow-viewctrl',
	viewModel : {
		type : 'batch-hourtimecard-viewmodel'
	},
	gridReference : 'taxOverrideWindowGrid',
	formReference : 'taxOverrideWindowForm',
	layout : 'border',
	modal : true,
	autoShow : true,
	closable : true,
	width : 457,
	height : 550,
	title : 'Tax Override',
	items :[{
	region : 'north',
			xtype : 'grid',
			modelName : 'CapsPay.model.timecard.TimecardWindow',
			itemId : 'taxOverrideWindowGrid',
			flex : 18,
			autoScroll : true,	
			columnLines: true,
			store : Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowStore'),
			reference: 'taxOverrideWindowGrid',
			plugins : [{
			ptype : 'cellediting',
			clicksToEdit : 1,
			pluginId : 'cellediting'
		}],
			selModel : {
			mode : 'MULTI',
			},
		columns : [{	
			text : 'Tax Type',
			minWidth : 165,
			dataIndex : 'description',
			filterField : {
				xtype : 'textfield'
			}
		},{	
		    text : 'Tax Override Amount',
			minWidth : 145,
			align : 'right',
			renderer : Ext.util.Format.numberRenderer('00000000.00'),
			dataIndex : 'taxOverrideAmount',
			editor: {
				xtype: 'numberfield',
				hideTrigger : true,
				decimalPrecision : 2,
               allowBlank: true,
               allowNegative: false,
               maxValue : 99999999.99,
			   maxLength : 10,
                listeners: {
                    change: 'onAmountChange'
                }
          }
		},{
			text : 'GTN Tax Amount',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			align : 'right',
			minWidth : 125,
			dataIndex : 'gtnTaxAmount'
		},{
			text : 'Tax Override Id',
			hidden : true,
			align : 'right',
			minWidth : 120,
			dataIndex : 'tcTaxOverrideId'
		},{
			text : 'Timecard Header Id',
			hidden : true,
			align : 'right',
			minWidth : 135,
			dataIndex : 'timecardHeaderId'
		}/*{
			text : 'Tax With Held',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			align : 'right',
			minWidth : 130,
			dataIndex : 'taxWithHeld'
		},*/],
		
	},{
	xtype : 'form',
	flex : 1,
    region :'south' ,
    reference : 'taxOverrideWindowForm',
	tbar:[{
			xtype : 'button',
			text : 'Save',
			handler : 'onSaveBtnClick'	
		},{
			xtype : 'button',
			text : 'Refresh',
			handler : 'onRefreshBtnClick',
		},{
			xtype : 'button',
			text : 'Clear',
			handler : 'onClearBtnClick'
	    },'->',{
		    xtype : 'displayfield',
		    renderer : Ext.util.Format.numberRenderer('0.00'),
			fieldLabel : 'Net Amount',
			minWidth : 130,
			align : 'right',
			reference : 'netAmount',
			value : '0.00'
			}],
	}],
	listeners : {
		beforeclose :'beforeClose'
	}
});