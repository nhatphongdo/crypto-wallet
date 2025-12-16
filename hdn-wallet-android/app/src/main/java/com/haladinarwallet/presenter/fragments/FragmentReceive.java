package com.haladinarwallet.presenter.fragments;

import android.app.Activity;
import android.content.Context;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.support.annotation.Nullable;
import android.support.v4.app.FragmentActivity;
import android.support.v7.widget.LinearLayoutManager;
import android.support.v7.widget.PagerSnapHelper;
import android.support.v7.widget.RecyclerView;
import android.text.format.DateUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.TextView;

import com.haladinarwallet.BreadApp;
import com.haladinarwallet.BuildConfig;
import com.haladinarwallet.R;
import com.haladinarwallet.presenter.customviews.BRButton;
import com.haladinarwallet.presenter.customviews.BRKeyboard;
import com.haladinarwallet.presenter.customviews.BRLinearLayoutWithCaret;
import com.haladinarwallet.presenter.fragments.utils.ModalDialogFragment;
import com.haladinarwallet.tools.adapter.WalletListAdapter;
import com.haladinarwallet.tools.animation.SlideDetector;
import com.haladinarwallet.tools.animation.UiUtils;
import com.haladinarwallet.tools.manager.BRClipboardManager;
import com.haladinarwallet.tools.manager.BRSharedPrefs;
import com.haladinarwallet.tools.qrcode.QRUtils;
import com.haladinarwallet.tools.threads.executor.BRExecutor;
import com.haladinarwallet.tools.util.BRConstants;
import com.haladinarwallet.tools.util.Utils;
import com.haladinarwallet.wallet.WalletsMaster;
import com.haladinarwallet.wallet.abstracts.BaseWalletManager;
import com.haladinarwallet.wallet.abstracts.OnBalanceChangedListener;
import com.haladinarwallet.wallet.util.CryptoUriParser;
import com.haladinarwallet.wallet.wallets.bitcoin.WalletBitcoinManager;

import java.math.BigDecimal;
import java.util.ArrayList;

import static com.platform.HTTPServer.URL_SUPPORT;


/**
 * BreadWallet
 * <p>
 * Created by Mihail Gutan <mihail@breadwallet.com> on 6/29/15.
 * Copyright (c) 2016 breadwallet LLC
 * <p>
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 * <p>
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 * <p>
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

public class FragmentReceive extends ModalDialogFragment implements OnBalanceChangedListener {
    private static final String TAG = FragmentReceive.class.getName();

    public TextView mTitle;
    public TextView mAddress;
    public ImageView mQrImage;
    private String mReceiveAddress;
    private View mSeparatorRequestView;
    private BRButton mShareButton;
    private Button mShareEmailButton;
    private Button mShareMessageButton;
    private Button mRequestButton;
    private BRLinearLayoutWithCaret mShareButtonsLayout;
    private BRLinearLayoutWithCaret mCopiedLayout;
    private boolean mIsShareButtonsShown = false;
    private boolean mShowRequestAnAmount;
    private ImageButton mCloseButton;
    private Handler mCopyHandler = new Handler();
    private BRKeyboard mKeyboard;
    private View mSeparatorHeaderView;
    private boolean mIsViewReceive;
    private ViewGroup mBackgroundLayout;
    private ViewGroup mSignalLayout;
    private RecyclerView mWalletRecycler;
    private WalletListAdapter mAdapter;

    @Override
    public View onCreateView(LayoutInflater inflater, ViewGroup container, Bundle savedInstanceState) {
        // The last two arguments ensure LayoutParams are inflated
        // properly.

        ViewGroup rootView = assignRootView((ViewGroup) inflater.inflate(R.layout.fragment_receive, container, false));
        mBackgroundLayout = assignBackgroundLayout((ViewGroup) rootView.findViewById(R.id.background_layout));
        mSignalLayout = assignSignalLayout((ViewGroup) rootView.findViewById(R.id.signal_layout));
        mTitle = rootView.findViewById(R.id.title);
        mAddress = rootView.findViewById(R.id.address_text);
        mQrImage = rootView.findViewById(R.id.qr_image);
        mShareButton = rootView.findViewById(R.id.share_button);
        mShareEmailButton = rootView.findViewById(R.id.share_email);
        mShareMessageButton = rootView.findViewById(R.id.share_text);
        mShareButtonsLayout = rootView.findViewById(R.id.share_buttons_layout);
        mCopiedLayout = rootView.findViewById(R.id.copied_layout);
        mRequestButton = rootView.findViewById(R.id.request_button);
        mKeyboard = rootView.findViewById(R.id.keyboard);
        mKeyboard.setBRButtonBackgroundResId(R.drawable.keyboard_white_button);
        mKeyboard.setDeleteImage(R.drawable.ic_delete_dark);
        int[] pinDigitButtonColors = getResources().getIntArray(R.array.pin_digit_button_colors_dark);
        mKeyboard.setButtonTextColor(pinDigitButtonColors);
        mKeyboard.setBRKeyboardColor(R.color.white);
        mSeparatorRequestView = rootView.findViewById(R.id.separator);
        mCloseButton = rootView.findViewById(R.id.close_button);
        mSeparatorHeaderView = rootView.findViewById(R.id.separator2);
        mSeparatorHeaderView.setVisibility(View.GONE);
        setListeners();
        mIsViewReceive = getArguments().getBoolean("receive");

        mWalletRecycler = rootView.findViewById(R.id.rv_wallet_list);
        mWalletRecycler.setLayoutManager(new LinearLayoutManager(getContext(), LinearLayoutManager.HORIZONTAL, false));
        // add pager behavior
        PagerSnapHelper snapHelper = new PagerSnapHelper();
        snapHelper.attachToRecyclerView(mWalletRecycler);
        ArrayList<BaseWalletManager> list = new ArrayList<>();
        BaseWalletManager wm = WalletsMaster.getInstance(getActivity()).getCurrentWallet(getActivity());
        list.add(wm);
        mAdapter = new WalletListAdapter(getContext(), list);
        mWalletRecycler.setAdapter(mAdapter);
        mAdapter.notifyDataSetChanged();

        mTitle.setText(getString(R.string.Receive_title) + " " + wm.getName() + " " + wm.getIso());

        Button mSendButton = rootView.findViewById(R.id.send_tab_button);
        mSendButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                getActivity().getSupportFragmentManager().popBackStack();
                UiUtils.showTransferFragment(getActivity(), true,null);
            }
        });

        WalletsMaster.getInstance(getActivity()).getCurrentWallet(getActivity()).addBalanceChangedListener(this);

        Button mCopyButton = rootView.findViewById(R.id.copy_button);
        mCopyButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                copyText();
            }
        });

        ImageButton faq = rootView.findViewById(R.id.faq_button);

        faq.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                Activity app = getActivity();
                if (app == null) {
                    Log.e(TAG, "onClick: app is null, can't start the webview with url: " + URL_SUPPORT);
                    return;
                }

                BaseWalletManager wm = WalletsMaster.getInstance(app).getCurrentWallet(app);
                UiUtils.showSupportFragment((FragmentActivity) app, BRConstants.FAQ_RECEIVE, wm);
            }
        });

        mSignalLayout.removeView(mShareButtonsLayout);
        mSignalLayout.removeView(mCopiedLayout);

        mSignalLayout.setLayoutTransition(UiUtils.getDefaultTransition());

//        mSignalLayout.setOnTouchListener(new SlideDetector(getContext(), mSignalLayout));

        return rootView;
    }


    private void setListeners() {
        mShareEmailButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                BaseWalletManager walletManager = WalletsMaster.getInstance(getActivity()).getCurrentWallet(getActivity());
                Uri cryptoUri = CryptoUriParser.createCryptoUrl(getActivity(), walletManager,
                        walletManager.decorateAddress(mReceiveAddress),
                        BigDecimal.ZERO, null, null, null);
                QRUtils.share("mailto:", getActivity(), cryptoUri.toString());


            }
        });
        mShareMessageButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                BaseWalletManager walletManager = WalletsMaster.getInstance(getActivity()).getCurrentWallet(getActivity());
                Uri cryptoUri = CryptoUriParser.createCryptoUrl(getActivity(), walletManager,
                        walletManager.decorateAddress(mReceiveAddress),
                        BigDecimal.ZERO, null, null, null);
                QRUtils.share("sms:", getActivity(), cryptoUri.toString());
            }
        });
        mShareButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                mIsShareButtonsShown = !mIsShareButtonsShown;
                showShareButtons(mIsShareButtonsShown);
            }
        });
        mAddress.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                copyText();
            }
        });
        mRequestButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                Activity app = getActivity();
                app.getFragmentManager().popBackStack();
                UiUtils.showRequestFragment((FragmentActivity) app);

            }
        });

        mBackgroundLayout.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                getActivity().onBackPressed();
            }
        });
        mQrImage.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!UiUtils.isClickAllowed()) return;
                copyText();
            }
        });

        mCloseButton.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                closeWithAnimation();
            }
        });
    }

    private void showShareButtons(boolean b) {
        if (!b) {
            mSignalLayout.removeView(mShareButtonsLayout);
            mShareButton.setType(9);
        } else {
            mSignalLayout.addView(mShareButtonsLayout, mShowRequestAnAmount ? mSignalLayout.getChildCount() - 2 : mSignalLayout.getChildCount());
            mShareButton.setType(3);
            showCopiedLayout(false);
        }
    }

    private void showCopiedLayout(boolean b) {
        if (!b) {
            mSignalLayout.removeView(mCopiedLayout);
            mCopyHandler.removeCallbacksAndMessages(null);
        } else {
            if (mSignalLayout.indexOfChild(mCopiedLayout) == -1) {
                mSignalLayout.addView(mCopiedLayout, mSignalLayout.indexOfChild(mShareButton));
                showShareButtons(false);
                mIsShareButtonsShown = false;
                mCopyHandler.postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        mSignalLayout.removeView(mCopiedLayout);
                    }
                }, DateUtils.SECOND_IN_MILLIS * 2);
            } else {
                mCopyHandler.removeCallbacksAndMessages(null);
                mSignalLayout.removeView(mCopiedLayout);
            }
        }
    }

    @Override
    public void onViewCreated(View view, @Nullable Bundle savedInstanceState) {
        super.onViewCreated(view, savedInstanceState);

        BaseWalletManager wm = WalletsMaster.getInstance(getActivity()).getCurrentWallet(getActivity());

        mShowRequestAnAmount = mIsViewReceive && wm.getUiConfiguration().isShowRequestedAmount();
        if (!mShowRequestAnAmount) {
            mSignalLayout.removeView(mSeparatorRequestView);
            mSignalLayout.removeView(mRequestButton);
//            mTitle.setText(getString(R.string.UnlockScreen_myAddress));
        }

        BRExecutor.getInstance().forLightWeightBackgroundTasks().execute(new Runnable() {
            @Override
            public void run() {
                updateQr();
            }
        });

    }

    private void updateQr() {
        final Context ctx = getContext() == null ? BreadApp.getBreadContext() : (Activity) getContext();
        BRExecutor.getInstance().forLightWeightBackgroundTasks().execute(new Runnable() {
            @Override
            public void run() {
                final BaseWalletManager wm = WalletsMaster.getInstance(ctx).getCurrentWallet(ctx);
                wm.refreshAddress(ctx);
                BRExecutor.getInstance().forMainThreadTasks().execute(new Runnable() {
                    @Override
                    public void run() {
                        if (mIsViewReceive) {
                            mReceiveAddress = wm.getAddress();
                        } else {
                            mReceiveAddress = WalletBitcoinManager.getInstance(ctx).getAddress();
                        }

                        String decorated = wm.decorateAddress(mReceiveAddress);
                        mAddress.setText(decorated);
                        Utils.correctTextSizeIfNeeded(mAddress);
                        Uri uri = CryptoUriParser.createCryptoUrl(ctx, wm, decorated, BigDecimal.ZERO, null, null, null);
                        boolean generated = QRUtils.generateQR(ctx, uri.toString(), mQrImage);
                        if (!generated)
                            throw new RuntimeException("failed to generate qr image for address");
                    }
                });
            }
        });

    }

    private void copyText() {
        Activity app = getActivity();
        BRClipboardManager.putClipboard(app, mAddress.getText().toString());
        //copy the legacy for testing purposes (testnet faucet money receiving)
        if (Utils.isEmulatorOrDebug(app) && BuildConfig.BITCOIN_TESTNET)
            BRClipboardManager.putClipboard(app, WalletsMaster.getInstance(app).getCurrentWallet(app).undecorateAddress(mAddress.getText().toString()));

        showCopiedLayout(true);
    }


    @Override
    public void onResume() {
        super.onResume();
    }

    @Override
    public void onPause() {
        super.onPause();
    }

    @Override
    public void onBalanceChanged(BigDecimal newBalance) {
        updateQr();
    }
}