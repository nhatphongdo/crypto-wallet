package com.haladinarwallet.presenter.activities;

import android.content.Intent;
import android.graphics.Color;
import android.os.Bundle;
import android.os.Handler;
import android.support.annotation.Nullable;
import android.support.v7.widget.CardView;
import android.support.v7.widget.LinearLayoutManager;
import android.support.v7.widget.PagerSnapHelper;
import android.support.v7.widget.RecyclerView;
import android.util.Log;
import android.view.View;
import android.view.animation.AnimationUtils;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.ScrollView;
import android.widget.ViewFlipper;

import com.haladinarwallet.R;
import com.haladinarwallet.presenter.activities.settings.SettingsActivity;
import com.haladinarwallet.presenter.activities.util.BRActivity;
import com.haladinarwallet.presenter.customviews.BRButton;
import com.haladinarwallet.presenter.customviews.BRNotificationBar;
import com.haladinarwallet.presenter.customviews.BRSearchBar;
import com.haladinarwallet.presenter.customviews.BRSearchBarInHome;
import com.haladinarwallet.presenter.customviews.BaseTextView;
import com.haladinarwallet.tools.adapter.WalletListAdapter;
import com.haladinarwallet.tools.animation.UiUtils;
import com.haladinarwallet.tools.listeners.RecyclerItemClickListener;
import com.haladinarwallet.tools.manager.BREventManager;
import com.haladinarwallet.tools.manager.BRSharedPrefs;
import com.haladinarwallet.tools.manager.InternetManager;
import com.haladinarwallet.tools.manager.PromptManager;
import com.haladinarwallet.tools.manager.TxManager;
import com.haladinarwallet.tools.sqlite.RatesDataSource;
import com.haladinarwallet.tools.threads.executor.BRExecutor;
import com.haladinarwallet.tools.util.BRConstants;
import com.haladinarwallet.tools.util.CurrencyUtils;
import com.haladinarwallet.tools.util.Utils;
import com.haladinarwallet.wallet.WalletsMaster;
import com.haladinarwallet.wallet.abstracts.BaseWalletManager;
import com.haladinarwallet.wallet.abstracts.OnTxListModified;
import com.haladinarwallet.wallet.wallets.bitcoin.WalletBitcoinManager;
import com.haladinarwallet.wallet.wallets.ethereum.WalletEthManager;
import com.platform.HTTPServer;
import com.rd.PageIndicatorView;

import java.math.BigDecimal;
import java.util.ArrayList;

/**
 * Created by byfieldj on 1/17/18.
 * <p>
 * Home activity that will show a list of a user's wallets
 */

public class HomeActivity extends BRActivity implements InternetManager.ConnectionReceiverListener, RatesDataSource.OnDataChanged,
        OnTxListModified {

    public static HomeActivity instance;

    private static final String TAG = HomeActivity.class.getSimpleName();

    private RecyclerView mWalletRecycler;
    private PageIndicatorView mWalletIndicatorView;
    private WalletListAdapter mAdapter;
    private BaseTextView mFiatTotal;
    private PromptManager.PromptItem mCurrentPrompt;
    public BRNotificationBar mNotificationBar;

    private BaseTextView mPromptTitle;
    private BaseTextView mPromptDescription;
    private BRButton mPromptContinue;
    private BRButton mPromptDismiss;
    private CardView mPromptCard;

    private LinearLayout mBuyLayout;
    private LinearLayout mTradeLayout;
    private LinearLayout mMenuLayout;

    public ViewFlipper mBarFlipper;
    private View mLastTransactions;
    private BRSearchBarInHome mSearchBar;
    private ImageButton mSearchIcon;
    private int mOpeningWallet = -1;

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_home);
        Log.e(TAG, "onCreate: 1");

        mWalletRecycler = findViewById(R.id.rv_wallet_list);
        mWalletIndicatorView = findViewById(R.id.walletIndicatorView);
        mFiatTotal = findViewById(R.id.total_assets_usd);

        mNotificationBar = findViewById(R.id.notification_bar);

        mPromptCard = findViewById(R.id.prompt_card);
        mPromptTitle = findViewById(R.id.prompt_title);
        mPromptDescription = findViewById(R.id.prompt_description);
        mPromptContinue = findViewById(R.id.continue_button);
        mPromptDismiss = findViewById(R.id.dismiss_button);

        mBuyLayout = findViewById(R.id.buy_layout);
        mTradeLayout = findViewById(R.id.trade_layout);
        mMenuLayout = findViewById(R.id.menu_layout);

        mBarFlipper = findViewById(R.id.tool_bar_flipper);
        mLastTransactions = findViewById(R.id.last_transactions);
        mSearchBar = findViewById(R.id.search_bar);
        mSearchIcon = findViewById(R.id.search_button);

        mBuyLayout.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String url = String.format(BRConstants.CURRENCY_PARAMETER_STRING_FORMAT, HTTPServer.URL_BUY, WalletBitcoinManager.getInstance(HomeActivity.this).getIso());
                UiUtils.startWebActivity(HomeActivity.this, url);
            }
        });

        mTradeLayout.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                UiUtils.startWebActivity(HomeActivity.this, HTTPServer.URL_TRADE);
            }
        });

        mMenuLayout.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent intent = new Intent(HomeActivity.this, SettingsActivity.class);
                intent.putExtra(SettingsActivity.EXTRA_MODE, SettingsActivity.MODE_SETTINGS);
                startActivity(intent);
                overridePendingTransition(R.anim.enter_from_bottom, R.anim.empty_300);
            }
        });

        ImageButton mMenuButton = findViewById(R.id.menu_button);
        mMenuButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent intent = new Intent(HomeActivity.this, MenuActivity.class);
                startActivity(intent);
                overridePendingTransition(R.anim.enter_from_left, R.anim.empty_300);
            }
        });

        mWalletRecycler.setLayoutManager(new LinearLayoutManager(this, LinearLayoutManager.HORIZONTAL, false));
        // add pager behavior
        PagerSnapHelper snapHelper = new PagerSnapHelper();
        snapHelper.attachToRecyclerView(mWalletRecycler);

        mWalletRecycler.addOnItemTouchListener(new RecyclerItemClickListener(this, mWalletRecycler, new RecyclerItemClickListener.OnItemClickListener() {
            @Override
            public void onItemClick(View view, int position, float x, float y) {
                if (position >= mAdapter.getItemCount() || position < 0) return;

                mOpeningWallet = position;
                UiUtils.showTransferFragment(HomeActivity.this, true, null);

//                if (mAdapter.getItemViewType(position) == 0) {
//                    BRSharedPrefs.putCurrentWalletIso(HomeActivity.this, mAdapter.getItemAt(position).getIso());
//                    Intent newIntent = new Intent(HomeActivity.this, WalletActivity.class);
//                    startActivity(newIntent);
//                    overridePendingTransition(R.anim.enter_from_right, R.anim.exit_to_left);
//                } else {
//                    Intent intent = new Intent(HomeActivity.this, AddWalletsActivity.class);
//                    startActivity(intent);
//                    overridePendingTransition(R.anim.enter_from_right, R.anim.exit_to_left);
//
//                }
            }

            @Override
            public void onLongItemClick(View view, int position) {

            }
        }));
        mWalletRecycler.addOnScrollListener(new RecyclerView.OnScrollListener() {
            @Override
            public void onScrolled(RecyclerView recyclerView, int dx, int dy) {
                super.onScrolled(recyclerView, dx, dy);
                int index = ((LinearLayoutManager) recyclerView.getLayoutManager()).findFirstCompletelyVisibleItemPosition();
                if (index < mAdapter.getItemCount() && index >= 0) {
                    mWalletIndicatorView.setSelection(index);
                    BRSharedPrefs.putCurrentWalletIso(HomeActivity.this, mAdapter.getItemAt(index).getIso());

                    updateUi();
                }
            }
        });

        TxManager.getInstance().init(this, savedInstanceState);

        setUpBarFlipper();
        mSearchIcon.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                if (!UiUtils.isClickAllowed()) {
                    return;
                }
                mBarFlipper.setDisplayedChild(1); //search bar
                mSearchBar.onShow(true);
                RelativeLayout.LayoutParams lp = (RelativeLayout.LayoutParams)mLastTransactions.getLayoutParams();
                lp.setMargins(Utils.getPixelsFromDps(HomeActivity.this, 0),
                        Utils.getPixelsFromDps(HomeActivity.this, 8),
                        Utils.getPixelsFromDps(HomeActivity.this, 0),
                        Utils.getPixelsFromDps(HomeActivity.this, 8));
                mLastTransactions.setLayoutParams(lp);
            }
        });

        mPromptDismiss.setColor(Color.parseColor("#b3c0c8"));
        mPromptDismiss.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                hidePrompt();
            }
        });

        mPromptContinue.setColor(Color.parseColor("#4b77f3"));
        mPromptContinue.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                PromptManager.PromptInfo info = PromptManager.getInstance().promptInfo(HomeActivity.this, mCurrentPrompt);
                if (info.listener != null)
                    info.listener.onClick(mPromptContinue);
                else
                    Log.e(TAG, "Continue :" + info.title + " (FAILED)");
            }
        });
        Log.e(TAG, "onCreate: 2");

        updateUi();

        instance = this;
    }

    public void hidePrompt() {
        mPromptCard.setVisibility(View.GONE);
        Log.e(TAG, "hidePrompt: " + mCurrentPrompt);
        if (mCurrentPrompt == PromptManager.PromptItem.SHARE_DATA) {
            BRSharedPrefs.putPromptDismissed(this, "shareData", true);
        } else if (mCurrentPrompt == PromptManager.PromptItem.FINGER_PRINT) {
            BRSharedPrefs.putPromptDismissed(this, "fingerprint", true);
        }
        if (mCurrentPrompt != null)
            BREventManager.getInstance().pushEvent("prompt." + PromptManager.getInstance().getPromptName(mCurrentPrompt) + ".dismissed");
        mCurrentPrompt = null;

    }

    private void showNextPromptIfNeeded() {
        PromptManager.PromptItem toShow = PromptManager.getInstance().nextPrompt(this);
        if (toShow != null) {
            mCurrentPrompt = toShow;
//            Log.d(TAG, "showNextPrompt: " + toShow);
            PromptManager.PromptInfo promptInfo = PromptManager.getInstance().promptInfo(this, toShow);
            mPromptCard.setVisibility(View.VISIBLE);
            mPromptTitle.setText(promptInfo.title);
            mPromptDescription.setText(promptInfo.description);
            mPromptContinue.setOnClickListener(promptInfo.listener);

        } else {
            Log.i(TAG, "showNextPrompt: nothing to show");
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        long start = System.currentTimeMillis();

        showNextPromptIfNeeded();

        populateWallets();

        TxManager.getInstance().onResume(this);

        new Handler().postDelayed(new Runnable() {
            @Override
            public void run() {
                mAdapter.startObserving();
            }
        }, 500);

        InternetManager.registerConnectionReceiver(this, this);

        updateUi();
        RatesDataSource.getInstance(this).addOnDataChangedListener(this);
        BRExecutor.getInstance().forLightWeightBackgroundTasks().execute(new Runnable() {
            @Override
            public void run() {
                Thread.currentThread().setName("BG:" + TAG + ":refreshBalances and address");
                WalletsMaster.getInstance(HomeActivity.this).refreshBalances(HomeActivity.this);
                WalletsMaster.getInstance(HomeActivity.this).getCurrentWallet(HomeActivity.this).refreshAddress(HomeActivity.this);
            }
        });

        onConnectionChanged(InternetManager.getInstance().isConnected(this));

        if (mOpeningWallet != -1) {
            mWalletRecycler.getLayoutManager().scrollToPosition(mOpeningWallet);
        }

        Log.e(TAG, "onResume: took: " + (System.currentTimeMillis() - start));
    }

    private void populateWallets() {
        ArrayList<BaseWalletManager> list = new ArrayList<>(WalletsMaster.getInstance(this).getAllWallets(this));
        mAdapter = new WalletListAdapter(this, list);
        mWalletRecycler.setAdapter(mAdapter);
        mAdapter.notifyDataSetChanged();
        mWalletIndicatorView.setCount(list.size());
        mWalletIndicatorView.setSelection(0);
    }

    @Override
    protected void onPause() {
        super.onPause();
        InternetManager.unregisterConnectionReceiver(this, this);
        mAdapter.stopObserving();
    }

    private void updateUi() {
        BRExecutor.getInstance().forLightWeightBackgroundTasks().execute(new Runnable() {
            @Override
            public void run() {
                final BigDecimal fiatTotalAmount = WalletsMaster.getInstance(HomeActivity.this).getAggregatedFiatBalance(HomeActivity.this);
                if (fiatTotalAmount == null) {
                    Log.e(TAG, "updateUi: fiatTotalAmount is null");
                    return;
                }
                BRExecutor.getInstance().forMainThreadTasks().execute(new Runnable() {
                    @Override
                    public void run() {
                        mFiatTotal.setText(CurrencyUtils.getFormattedAmount(HomeActivity.this,
                                BRSharedPrefs.getPreferredFiatIso(HomeActivity.this), fiatTotalAmount));
                        mAdapter.notifyDataSetChanged();
                    }
                });

                Thread.currentThread().setName("BG:" + TAG + ":updateTxList");
                TxManager.getInstance().updateTxList(HomeActivity.this);

                final BaseWalletManager wallet = WalletsMaster.getInstance(HomeActivity.this).getCurrentWallet(HomeActivity.this);
                wallet.addTxListModifiedListener(HomeActivity.this);

                WalletEthManager.getInstance(HomeActivity.this).estimateGasPrice();
                wallet.refreshCachedBalance(HomeActivity.this);
                if (wallet.getConnectStatus() != 2) {
                    wallet.connect(HomeActivity.this);
                }
            }
        });
    }

    private void setUpBarFlipper() {
        mBarFlipper.setInAnimation(AnimationUtils.loadAnimation(this, R.anim.flipper_enter));
        mBarFlipper.setOutAnimation(AnimationUtils.loadAnimation(this, R.anim.flipper_exit));
    }

    public void resetFlipper() {
        mBarFlipper.setDisplayedChild(0);
        RelativeLayout.LayoutParams lp = (RelativeLayout.LayoutParams)mLastTransactions.getLayoutParams();
        lp.setMargins(Utils.getPixelsFromDps(HomeActivity.this, 0),
                Utils.getPixelsFromDps(HomeActivity.this, -120),
                Utils.getPixelsFromDps(HomeActivity.this, 0),
                Utils.getPixelsFromDps(HomeActivity.this, 8));
        mLastTransactions.setLayoutParams(lp);
    }

    @Override
    public void onConnectionChanged(boolean isConnected) {
        Log.d(TAG, "onConnectionChanged: isConnected: " + isConnected);
        if (isConnected) {
            if (mNotificationBar != null) {
                mNotificationBar.setVisibility(View.GONE);
            }

            if (mAdapter != null) {
                mAdapter.startObserving();
            }
        } else {
            if (mNotificationBar != null) {
                mNotificationBar.setVisibility(View.VISIBLE);
            }
        }

    }

    public void closeNotificationBar() {
        mNotificationBar.setVisibility(View.GONE);
    }

    @Override
    public void onChanged() {
        updateUi();
    }

    @Override
    public void txListModified(String hash) {
        BRExecutor.getInstance().forMainThreadTasks().execute(new Runnable() {
            @Override
            public void run() {
                Thread.currentThread().setName("UI:" + TAG + ":updateUi");
                updateUi();
            }
        });
    }

    public void reset() {
        mOpeningWallet = -1;
    }
}