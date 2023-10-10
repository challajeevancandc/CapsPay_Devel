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
	width : 660,
	height : 600,
	title : 'Tax Override',
	items :[{
		
	region : 'north',
			xtype : 'grid',
			modelName : 'CapsPay.model.timecard.TimecardWindow',
			itemId : 'taxOverrideWindowGrid',
			flex : 25,
			autoScroll : true,	
			store : Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowStore'),
			reference: 'taxOverrideWindowGrid',
			plugins : [{
			ptype : 'cellediting',
			clicksToEdit : 1,
			pluginId : 'cellediting'
		}],
			selModel : {
			mode : 'MULTI',
			selType : 'checkboxmodel'
			},
		columns : [{	
			text : 'Tax Type',
			minWidth : 200,
			dataIndex : 'description',
			filterField : {
				xtype : 'textfield'
			}
		},{	
		    text : 'Tax Override Amount',
			minWidth : 150,
			align : 'right',
			renderer : Ext.util.Format.numberRenderer('00000000.00'),
			dataIndex : 'taxOverrideAmount',
			editor: {
				xtype : 'customnumberfield',
				decimalPrecision : 8,
				//name : 'taxOverrideAmount',
               allowBlank: false,
               allowNegative: false,
               maxValue : 99999999,
			   maxLength : 8 
          }
		},{
			text : 'Tax Override Id',
			hidden : true,
			align : 'right',
			minWidth : 115,
			dataIndex : 'tcTaxOverrideId'
		},{
			text : 'Timecard Header Id',
			hidden : true,
			align : 'right',
			minWidth : 135,
			dataIndex : 'timecardHeaderId'
		}]
	},{
	xtype : 'form',
	flex : 1,
    region :'south' ,
    reference : 'taxOverrideWindowForm',
	items:[{
			xtype : 'button',
			minWidth : 100,
			text : 'Save',
			iconCls : 'save-icon',
			style: 'background-color: hex;',
			handler : 'onTaxOverrideSaveBtnClick'	
		},{
			xtype : 'button',
			minWidth : 100,
			text : 'Refresh',
			iconCls : 'refresh-icon',
			style: 'background-color: hex;',
			handler : 'onTaxOverrideRefreshBtnClick',
		},{
			xtype : 'button',
			minWidth : 100,
			text : 'Clear',
			style: 'background-color: hex;',
			handler : 'onTaxOverrideClearBtnClick'
	}]
	}]
});