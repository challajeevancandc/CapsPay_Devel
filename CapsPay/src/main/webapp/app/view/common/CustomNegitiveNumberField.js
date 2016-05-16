/**
 * this class or numberfield is configurable
 * @author kshahu
 */
Ext.define('CapsPay.view.common.CustomNegitiveNumberField',{
    extend :'Ext.form.field.Number',
    requires :['Ext.form.field.Number'],
    xtype : 'customnegitivenumberfield',
    selectOnFocus  : true,
//    minValue : 0, //prevents negative numbers
    // Remove spinner buttons, and arrow key and mouse wheel listeners
    hideTrigger : true,
    keyNavEnabled : false,
    mouseWheelEnabled : false,
    value : 0.0,//default value
    forcePrecision : true,    // #defaults to false
    decimalPrecision : 2,
    baseChars: '0123456789=+-/*',
    initComponent : function() {
        var me = this;
        if (me.decimalSeparator === null) {
            me.decimalSeparator = Ext.util.Format.decimalSeparator;
        }
        me.callParent();
        me.setMinValue(me.minValue);
        me.setMaxValue(me.maxValue);
        
    },
        setValue : function(v){
            v = typeof v == 'number' ? v : String(v).replace(this.decimalSeparator, ".");
            v = isNaN(v) ? '' : String(v).replace(".", this.decimalSeparator);
            return Ext.form.NumberField.superclass.setValue.call(this, v);
        },

        fixPrecision : function(value){
            var nan = isNaN(value);
            if(!this.allowDecimals || this.decimalPrecision == -1 || nan || !value){
            return nan ? '' : value;
            }
            var val = parseFloat(value).toFixed(this.decimalPrecision);
            return val;
        },
        valueToRaw: function(value) {
            var me = this,
            decimalSeparator = me.decimalSeparator;
            value = me.parseValue(value);
            value = me.fixPrecision(value);
            value = Ext.isNumber(value) ? value : parseFloat(String(value).replace(decimalSeparator, '.'));
            if (isNaN(value))
            {
              value = '';
            } else {
              value = me.forcePrecision ? value.toFixed(me.decimalPrecision) : parseFloat(value);
              value = String(value).replace(".", decimalSeparator);
            }
            return value;
       },
       onBlur : function(e) {
        var me = this,
            v = me.rawToValue(me.getRawValue());

        if (!Ext.isEmpty(v)) {
            me.setValue(v);
        }
        else{
                me.setValue(me.minValue);
           }
        me.callParent([e]);
    }
});