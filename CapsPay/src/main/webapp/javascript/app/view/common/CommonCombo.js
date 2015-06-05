/**
 * define view/class as common combo to avoid the write some property again and again like valuefield,displayfield,querymode
 * in combo instead of this just give xtype in form or panel for combo.
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CommonCombo',{
	extend:'Ext.form.field.ComboBox',
	xtype:'app-commoncombo',
	queryMode:'local',
	displayField:'value',
	valueField:'id'
	
});