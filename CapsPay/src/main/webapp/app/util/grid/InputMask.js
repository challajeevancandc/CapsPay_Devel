Ext.define('CapsPay.util.grid.InputMask', {
    extend: 'Ext.plugin.Abstract',
    alias: 'plugin.inputmask',
    init: function (cmp) {
        this.setCmp(cmp);
        cmp.on('render', this.onRender, this);
        cmp.getActualValue = function () {
            return cmp.actualValue;
        };
    },
    onRender: function () {
        var me=this;
        var cmp = me.getCmp();
        cmp.actualValue = '';
        cmp.inputEl.on('keyup', me.keyup, me);
        // Add paste event listener
        cmp.inputEl.on('paste', function(event) {
            // Defer to allow paste action to complete before masking
            Ext.defer(function () {
                me.onInput(false);
            }, 5);
        });
    },
    keyup: function (event) {
        var me = this;
        var key = event.event.key;
        if (key == 'Backspace' || key == 'Delete') {
            var cursorPosition= me.getCursorPosition();
            // Delay setting the cursor position to ensure DOM update is complete
            Ext.defer(function () {
                me.getCmp().inputEl.focus(); // Make sure the field is focused
                me.getCmp().inputEl.dom.setSelectionRange(cursorPosition, cursorPosition);
            }, 5);
            me.onInput(true);
        } else if(key >= 0 && key <= 9){
            var cursorPosition1= me.getCursorPosition();
            if(cursorPosition1==4 || cursorPosition1==7){
                cursorPosition1=cursorPosition1+1;
            }
            // Delay to ensure value update before setting cursor position
            Ext.defer(function () {
                me.getCmp().inputEl.focus(); // Make sure the field is focused
                me.getCmp().inputEl.dom.setSelectionRange(cursorPosition1, cursorPosition1);
            }, 5); // Adjust the delay if needed
            me.onInput(false);
        } else if (key == 'v' && event.event.ctrlKey) {
            Ext.defer(function () {
                me.getCmp().inputEl.focus(); // Make sure the field is focused
                me.getCmp().inputEl.dom.setSelectionRange(cursorPosition1, cursorPosition1);
            }, 5); // Adjust the delay if needed
            me.onInput(false);
        }
    },
    onInput: function (isDeleteOrBackspace) {
        var cmp = this.getCmp();
        if (isDeleteOrBackspace) {
            if(cmp.getValue() == ""){
                cmp.actualValue = '';
            }
        } else {
            // Get current raw value without dashes
            var rawValue = cmp.getValue().replace(/-/g, '');

            // Update actualValue to full raw digits
            cmp.actualValue = rawValue;

            // If the input is empty, clear actualValue
            if (rawValue.length === 0) {
                cmp.actualValue = '';
                cmp.setValue('');
                return;
            }
        }
        // Reset actualValue when row is changed
        if (cmp.getValue().replaceAll('-', '').length < 10) {
            var maskedValue = '';
            switch (cmp.rawValue.replaceAll('-', '').length) {
                case 0:
                    break;
                case 1:
                    maskedValue = 'X';
                    break;
                case 2:
                    maskedValue = 'XX';
                    break;
                case 3:
                    maskedValue = 'XXX';
                    break;
                case 4:
                    maskedValue = 'XXX-X';
                    break;
                case 5:
                    maskedValue = 'XXX-XX';
                    break;
                case 6:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-1);
                    break;
                case 7:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-2);
                    break;
                case 8:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-3);
                    break;
                case 9:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-4);
                    break;
                default:
                    maskedValue = 'XXX-XX-' + cmp.getValue().replaceAll('-', '').slice(-4);
                    break;
            }
            cmp.setValue(maskedValue);
        } else {
            cmp.setValue(cmp.getValue().slice(0, -1));
        }
    },

    //add constructor
    constructor: function (config) {
        this.initConfig(config);
    },
    //add 0-param constructor
    constructor: function () {
        this.initConfig();
    },
    getCursorPosition: function () {
        var me = this;
        var cmp = me.getCmp();
        var el = cmp.inputEl.el.dom;
        return el.selectionStart || 0;
    },

// Function to get the index of the character being deleted
    getDeletedIndex: function (event) {
        var me = this;
        var cursorPosition = me.getCursorPosition();
        if (event.event.key === 'Backspace') {
            return Math.max(cursorPosition - 1, 0);
        } else if (event.event.key === 'Delete') {
            return cursorPosition;
        }
        return -1; // Not a delete action
    },
});
