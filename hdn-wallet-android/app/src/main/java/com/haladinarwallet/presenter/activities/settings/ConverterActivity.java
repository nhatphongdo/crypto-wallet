package com.haladinarwallet.presenter.activities.settings;

import android.content.Context;
import android.graphics.Color;
import android.os.Bundle;
import android.support.v7.widget.LinearLayoutManager;
import android.support.v7.widget.RecyclerView;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.EditText;
import android.widget.ImageButton;
import android.widget.TextView;

import com.haladinarwallet.R;
import com.haladinarwallet.presenter.activities.util.BRActivity;
import com.haladinarwallet.presenter.customviews.BREdit;
import com.haladinarwallet.presenter.entities.CurrencyEntity;
import com.haladinarwallet.tools.sqlite.RatesDataSource;

import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Callable;

public class ConverterActivity extends BRActivity {

    public static boolean appVisible = false;
    private static ConverterActivity app;

    private static int scrollDistance = 100;

    public static ConverterActivity getApp() {
        return app;
    }

    private BREdit fromValue;
    private BREdit toValue;
    private RecyclerView fromCurrencies;
    private RecyclerView toCurrencies;
    private CurrencyListAdapter fromAdapter;
    private CurrencyListAdapter toAdapter;
    private TextWatcher fromValueWatcher;
    private TextWatcher toValueWatcher;
    private List<CurrencyEntity> currencies;
    private boolean fromWatcherDisabled;
    private boolean toWatcherDisabled;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_converter);

        ImageButton backButton = findViewById(R.id.back_button);
        backButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                onBackPressed();
            }
        });

        ImageButton resetButton = findViewById(R.id.reset_button);
        resetButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                fromValue.setText("");
                toValue.setText("");
                fromAdapter.setSelectedCurrency("BTC");
                toAdapter.setSelectedCurrency("HDN");
            }
        });

        fromValue = findViewById(R.id.from_value);
        toValue = findViewById(R.id.to_value);
        fromCurrencies = findViewById(R.id.from_currency);
        toCurrencies = findViewById(R.id.to_currency);

        currencies = RatesDataSource.getInstance(this).getAllCurrencies(this, "BTC");
        // Get rate for ETH and BTC, and remove BCH
        currencies.remove(0);
        CurrencyEntity btc = new CurrencyEntity();
        btc.code = "BTC";
        btc.name = "Bitcoin";
        btc.iso = "BTC";
        btc.rate = 1;
        currencies.add(0, btc);
        CurrencyEntity eth = RatesDataSource.getInstance(this).getCurrencyByCode(this, "ETH", "BTC");
        eth.code = "ETH";
        eth.iso = "BTC";
        eth.rate = 1 / eth.rate;
        currencies.add(1, eth);
        CurrencyEntity hdn = RatesDataSource.getInstance(this).getCurrencyByCode(this, "HDN", "BTC");
        if (hdn == null) {
            CurrencyEntity usd = RatesDataSource.getInstance(this).getCurrencyByCode(this, "BTC", "USD");
            hdn = new CurrencyEntity();
            hdn.name = "Haladinar";
            hdn.rate = usd.rate / 0.2F;
        }
        else {
            hdn.rate = 1 / hdn.rate;
        }
        hdn.code = "HDN";
        hdn.iso = "BTC";
        currencies.add(2, hdn);

        fromCurrencies.setLayoutManager(new LinearLayoutManager(ConverterActivity.this, RecyclerView.VERTICAL, false));
        fromAdapter = new CurrencyListAdapter(ConverterActivity.this, currencies, 0xFFFFFF00, new Callable<Void>() {
            @Override
            public Void call() {
                fromCurrencies.scrollToPosition(fromAdapter.getSelectedIndex());
                convert(true);
                return null;
            }
        });
        fromCurrencies.setAdapter(fromAdapter);
        fromAdapter.setSelectedCurrency("BTC");
        fromValue.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView textView, int actionId, KeyEvent keyEvent) {
                if (actionId == EditorInfo.IME_ACTION_DONE) {
                    InputMethodManager imm = (InputMethodManager)textView.getContext().getSystemService(Context.INPUT_METHOD_SERVICE);
                    imm.hideSoftInputFromWindow(textView.getWindowToken(), 0);
                    return true;
                }
                return false;
            }
        });

        toCurrencies.setLayoutManager(new LinearLayoutManager(ConverterActivity.this, RecyclerView.VERTICAL, false));
        toAdapter = new CurrencyListAdapter(ConverterActivity.this, currencies, 0xFFFFFF00, new Callable<Void>() {
            @Override
            public Void call() {
                toCurrencies.scrollToPosition(toAdapter.getSelectedIndex());
                convert(false);
                return null;
            }
        });
        toCurrencies.setAdapter(toAdapter);
        toAdapter.setSelectedCurrency("HDN");
        toCurrencies.smoothScrollBy(0, scrollDistance);
        toValue.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView textView, int actionId, KeyEvent keyEvent) {
                if (actionId == EditorInfo.IME_ACTION_DONE) {
                    InputMethodManager imm = (InputMethodManager)textView.getContext().getSystemService(Context.INPUT_METHOD_SERVICE);
                    imm.hideSoftInputFromWindow(textView.getWindowToken(), 0);
                    return true;
                }
                return false;
            }
        });

        ImageButton fromUpButton = findViewById(R.id.from_up_button);
        fromUpButton.setOnTouchListener(new View.OnTouchListener() {
            @Override
            public boolean onTouch(View v, MotionEvent event) {
                if (event.getAction() == MotionEvent.ACTION_DOWN) {
                    fromCurrencies.smoothScrollBy(0, -scrollDistance);
                }
                return false;
            }
        });

        ImageButton fromDownButton = findViewById(R.id.from_down_button);
        fromDownButton.setOnTouchListener(new View.OnTouchListener() {
            @Override
            public boolean onTouch(View v, MotionEvent event) {
                if (event.getAction() == MotionEvent.ACTION_DOWN) {
                    fromCurrencies.smoothScrollBy(0, scrollDistance);
                }
                return false;
            }
        });

        ImageButton toUpButton = findViewById(R.id.to_up_button);
        toUpButton.setOnTouchListener(new View.OnTouchListener() {
            @Override
            public boolean onTouch(View v, MotionEvent event) {
                if (event.getAction() == MotionEvent.ACTION_DOWN) {
                    toCurrencies.smoothScrollBy(0, -scrollDistance);
                }
                return false;
            }
        });

        ImageButton toDownButton = findViewById(R.id.to_down_button);
        toDownButton.setOnTouchListener(new View.OnTouchListener() {
            @Override
            public boolean onTouch(View v, MotionEvent event) {
                if (event.getAction() == MotionEvent.ACTION_DOWN) {
                    toCurrencies.smoothScrollBy(0, scrollDistance);
                }
                return false;
            }
        });

        ImageButton switchButton = findViewById(R.id.switch_button);
        switchButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String from = fromValue.getText().toString();
                String to = toValue.getText().toString();
                String fromCur = fromAdapter.getSelectedCurrency();
                String toCur = toAdapter.getSelectedCurrency();

                fromAdapter.setSelectedCurrency(toCur);
                toAdapter.setSelectedCurrency(fromCur);
                fromCurrencies.scrollToPosition(fromAdapter.getSelectedIndex());
                toCurrencies.scrollToPosition(toAdapter.getSelectedIndex());

                fromValue.setText(to);
                toValue.setText(from);
            }
        });

        fromWatcherDisabled = false;
        toWatcherDisabled = false;

        fromValueWatcher = new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                if (fromWatcherDisabled) {
                    return;
                }

                convert(true);
            }

            @Override
            public void afterTextChanged(Editable s) {
            }
        };

        toValueWatcher = new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
                if (toWatcherDisabled) {
                    return;
                }

                convert(false);
            }

            @Override
            public void afterTextChanged(Editable s) {
            }
        };
    }

    @Override
    protected void onResume() {
        super.onResume();
        appVisible = true;
        app = this;

        fromValue.addTextChangedListener(fromValueWatcher);
        toValue.addTextChangedListener(toValueWatcher);
    }

    @Override
    protected void onPause() {
        super.onPause();
        appVisible = false;
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();

        fromValue.removeTextChangedListener(fromValueWatcher);
        toValue.removeTextChangedListener(toValueWatcher);
    }

    @Override
    public void onBackPressed() {
        super.onBackPressed();
        overridePendingTransition(R.anim.enter_from_left, R.anim.exit_to_right);
    }

    private void convert(boolean isFrom) {
        String from = fromValue.getText().toString();
        String to = toValue.getText().toString();
        String fromCur = fromAdapter.getSelectedCurrency();
        String toCur = toAdapter.getSelectedCurrency();

        CurrencyEntity fromCurEnt = null;
        CurrencyEntity toCurEnt = null;
        for (CurrencyEntity item : currencies) {
            if (item.code.equalsIgnoreCase(fromCur)) {
                fromCurEnt = item;
            }
            if (item.code.equalsIgnoreCase(toCur)) {
                toCurEnt = item;
            }
        }

        if (fromCurEnt != null && toCurEnt != null) {
            Log.e("Converter", from + " -> " + to + ", " + fromCur + " -> " + toCur + ", " + fromCurEnt.rate + " -> " + toCurEnt.rate);
            try {
                if (isFrom) {
                    float value = Float.parseFloat(from);
                    value = value * toCurEnt.rate / fromCurEnt.rate;
                    toWatcherDisabled = true;
                    DecimalFormat formatter = new DecimalFormat("#.##################");
                    toValue.setText(formatter.format(value));
                    toWatcherDisabled = false;
                }
                else {
                    float value = Float.parseFloat(to);
                    value = value * fromCurEnt.rate / toCurEnt.rate;
                    fromWatcherDisabled = true;
                    DecimalFormat formatter = new DecimalFormat("#.##################");
                    fromValue.setText(formatter.format(value));
                    fromWatcherDisabled = false;
                }
            }
            catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    public class CurrencyListAdapter extends RecyclerView.Adapter<CurrencyListAdapter.CurrencyItemViewHolder> {
        public final String TAG = CurrencyListAdapter.class.getName();

        private final Context mContext;
        private final ArrayList<CurrencyEntity> mList;
        private String mSelectedCurrency;
        private int mSelectedIndex;
        private int mSelectedColor;
        private Callable<Void> onSelectionChanged;

        public int getSelectedIndex() {
            return mSelectedIndex;
        }

        public String getSelectedCurrency() {
            return mSelectedCurrency;
        }

        public void setSelectedCurrency(String currency) {
            mSelectedCurrency = currency;
            for (int i = 0; i < mList.size(); i++) {
                if (mList.get(i).code.equalsIgnoreCase(currency)) {
                    mSelectedIndex = i;
                    break;
                }
            }
            this.notifyDataSetChanged();
        }

        public CurrencyListAdapter(Context mContext, List<CurrencyEntity> list, int selectedColor, Callable<Void> onSelectionChanged) {

            super();

            this.mContext = mContext;
            this.mList = new ArrayList<>();
            this.mList.addAll(list);
            this.mSelectedColor = selectedColor;
            this.onSelectionChanged = onSelectionChanged;
        }

        public class CurrencyItemViewHolder extends RecyclerView.ViewHolder {

            public View mView;
            public TextView mTextView;

            public CurrencyItemViewHolder(View v, final Callable<Void> onSelectionChanged) {
                super(v);
                mView = v;
                mTextView = v.findViewById(R.id.currency_item_text);
                mView.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        mSelectedCurrency = mTextView.getText().toString();
                        mSelectedIndex = (int) mView.getTag();

                        try {
                            onSelectionChanged.call();
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }
                });
            }
        }

        // Create new views (invoked by the layout manager)
        @Override
        public CurrencyItemViewHolder onCreateViewHolder(ViewGroup parent, int viewType) {
            // create a new view
            final View v = LayoutInflater.from(mContext)
                    .inflate(R.layout.currency_converter_item, parent, false);

            final CurrencyListAdapter self = this;
            CurrencyItemViewHolder holder = new CurrencyItemViewHolder(v, new Callable<Void>() {
                @Override
                public Void call() {
                    self.notifyDataSetChanged();

                    try {
                        onSelectionChanged.call();
                    } catch (Exception e) {
                        e.printStackTrace();
                    }

                    return null;
                }
            });
            return holder;
        }

        // Replace the contents of a view (invoked by the layout manager)
        @Override
        public void onBindViewHolder(CurrencyItemViewHolder holder, int position) {
            holder.mView.setTag(position);
            holder.mTextView.setText(mList.get(position).code);
            if (mList.get(position).code.equalsIgnoreCase(mSelectedCurrency)) {
                holder.mTextView.setTextColor(0xFFD95454);
                holder.mTextView.setBackgroundColor(Color.WHITE);
            } else {
                holder.mTextView.setTextColor(0xFFFFFFFF);
                holder.mTextView.setBackgroundColor(Color.TRANSPARENT);
            }
        }

        // Return the size of your dataset (invoked by the layout manager)
        @Override
        public int getItemCount() {
            return mList.size();
        }

    }
}
