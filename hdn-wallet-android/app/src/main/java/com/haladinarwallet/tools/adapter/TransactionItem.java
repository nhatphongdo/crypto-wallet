package com.haladinarwallet.tools.adapter;

import android.app.Activity;
import android.content.Context;
import android.support.annotation.NonNull;
import android.support.constraint.ConstraintLayout;
import android.support.v7.widget.RecyclerView;
import android.text.format.DateUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.ImageView;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;

import com.haladinarwallet.R;
import com.haladinarwallet.core.ethereum.BREthereumToken;
import com.haladinarwallet.presenter.customviews.BaseTextView;
import com.haladinarwallet.presenter.entities.TxUiHolder;
import com.haladinarwallet.tools.manager.BRSharedPrefs;
import com.haladinarwallet.tools.threads.executor.BRExecutor;
import com.haladinarwallet.tools.util.BRDateUtil;
import com.haladinarwallet.tools.util.CurrencyUtils;
import com.haladinarwallet.tools.util.Utils;
import com.haladinarwallet.wallet.WalletsMaster;
import com.haladinarwallet.wallet.abstracts.BaseWalletManager;
import com.haladinarwallet.wallet.wallets.CryptoTransaction;
import com.haladinarwallet.wallet.wallets.ethereum.WalletEthManager;
import com.mikepenz.fastadapter.FastAdapter;
import com.mikepenz.fastadapter.items.AbstractItem;
import com.platform.entities.TxMetaData;
import com.platform.tools.KVStoreManager;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;


/**
 * BreadWallet
 * <p>
 * Created by Mihail Gutan <mihail@breadwallet.com> on 7/27/15.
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

public class TransactionItem extends AbstractItem<TransactionItem, TransactionItem.TxHolder> {
    public static final String TAG = TransactionItem.class.getName();

    private final Context mContext;
    private TxUiHolder mItem;
    private TxMetaData mMetaData;

    private boolean mIsUpdatingData;

    public TransactionItem(Context context, TxUiHolder item) {
        this.mContext = context;
        this.mItem = item;
        updateData();
    }

    public void updateData() {
        if (mIsUpdatingData) {
            return;
        }
        BaseWalletManager wm = WalletsMaster.getInstance(mContext).getCurrentWallet(mContext);

        mMetaData = KVStoreManager.getInstance().getTxMetaData(mContext, mItem.getTxHash());
        if (System.currentTimeMillis() - mItem.getTimeStamp() < DateUtils.HOUR_IN_MILLIS) {
            if (mMetaData == null) {
                mMetaData = KVStoreManager.getInstance().createMetadata(mContext, wm,
                        new CryptoTransaction(mItem.getTransaction()));
                KVStoreManager.getInstance().putTxMetaData(mContext, mMetaData, mItem.getTxHash());
            } else if (mMetaData.exchangeRate == 0) {
                mMetaData.exchangeRate = wm.getFiatExchangeRate(mContext).doubleValue();
                mMetaData.exchangeCurrency = BRSharedPrefs.getPreferredFiatIso(mContext);
                Log.d(TAG, "MetaData not null");
                KVStoreManager.getInstance().putTxMetaData(mContext, mMetaData, mItem.getTxHash());
            }
        }

        mIsUpdatingData = false;
    }

    @Override
    public void bindView(TxHolder viewHolder, List<Object> payloads) {
        super.bindView(viewHolder, payloads);
        viewHolder.setIsRecyclable(false);
        setTexts(viewHolder);
    }

    @Override
    public void unbindView(TxHolder holder) {
        super.unbindView(holder);
    }

    @Override
    public TxHolder getViewHolder(View v) {
        return new TxHolder(v);
    }

    @Override
    public int getType() {
        return R.id.last_transactions;
    }

    @Override
    public int getLayoutRes() {
        return R.layout.tx_item;
    }

    private void setTexts(final TxHolder convertView) {
        BaseWalletManager wm = WalletsMaster.getInstance(mContext).getCurrentWallet(mContext);

        String commentString = "";
        if (mMetaData != null) {
            if (mMetaData.comment != null) {
                commentString = mMetaData.comment;
            }
        }

        boolean received = mItem.isReceived();
        int amountColor = received ? R.color.transaction_amount_received_color : R.color.total_assets_usd_color;

        convertView.transactionAmount.setTextColor(mContext.getResources().getColor(amountColor, null));

        // If this transaction failed, show the "FAILED" indicator in the cell
        if (!mItem.isValid())
            showTransactionFailed(convertView, mItem, received);

        BigDecimal cryptoAmount = mItem.getAmount().abs();

        BREthereumToken tkn = null;
        if (wm.getIso().equalsIgnoreCase("ETH"))
            tkn = WalletEthManager.getInstance(mContext).node.lookupToken(mItem.getTo());
        // it's a token transfer ETH tx
        if (tkn != null) {
            cryptoAmount = mItem.getFee();
        }
        boolean isCryptoPreferred = BRSharedPrefs.isCryptoPreferred(mContext);
        String preferredIso = isCryptoPreferred ? wm.getIso() : BRSharedPrefs.getPreferredFiatIso(mContext);
        BigDecimal amount = isCryptoPreferred ? cryptoAmount : wm.getFiatForSmallestCrypto(mContext, cryptoAmount, null);
        if (!received && amount != null) {
            amount = amount.negate();
        }
        String formattedAmount = CurrencyUtils.getFormattedAmount(mContext, preferredIso, amount, wm.getUiConfiguration().getMaxDecimalPlacesForUi());
        convertView.transactionAmount.setText(formattedAmount);
        int blockHeight = mItem.getBlockHeight();
        int lastBlockHeight = BRSharedPrefs.getLastBlockHeight(mContext, wm.getIso());
        int confirms = blockHeight == Integer.MAX_VALUE ? 0 : lastBlockHeight - blockHeight + 1;
        int level;
        if (confirms <= 0) {
            long relayCount = wm.getRelayCount(mItem.getTxHash());
            if (relayCount <= 0)
                level = 0;
            else if (relayCount == 1)
                level = 1;
            else
                level = 2;
        } else {
            if (confirms >= 4) {
                level = 6;
            } else {
                level = confirms + 2;
            }
        }
        if (level > 0 && level < 5) {
            showTransactionProgress(convertView, level * 20);
        }
        String sentTo = String.format(mContext.getString(R.string.Transaction_sentTo), wm.decorateAddress(mItem.getTo()));
        String receivedVia = String.format(mContext.getString(R.string.TransactionDetails_receivedVia), wm.decorateAddress(mItem.getTo()));

        String sendingTo = String.format(mContext.getString(R.string.Transaction_sendingTo), wm.decorateAddress(mItem.getTo()));
        String receivingVia = String.format(mContext.getString(R.string.TransactionDetails_receivingVia), wm.decorateAddress(mItem.getTo()));

        if (level > 4) {
            convertView.transactionDetail.setText(!commentString.isEmpty() ? commentString : (!received ? sentTo : receivedVia));
        } else {
            convertView.transactionDetail.setText(!commentString.isEmpty() ? commentString : (!received ? sendingTo : receivingVia));
        }
        if (tkn != null) // it's a token transfer ETH tx
            convertView.transactionDetail.setText(String.format(mContext.getString(R.string.Transaction_tokenTransfer), tkn.getSymbol()));

        //if it's 0 we use the current time.
        long timeStamp = mItem.getTimeStamp() == 0 ? System.currentTimeMillis() : mItem.getTimeStamp() * DateUtils.SECOND_IN_MILLIS;

        String shortDate = BRDateUtil.getShortDate(timeStamp);

        convertView.transactionDate.setText(shortDate);
    }

    private void showTransactionProgress(TxHolder holder, int progress) {
        if (progress < 100) {
            holder.transactionProgress.setVisibility(View.VISIBLE);
            holder.transactionDate.setVisibility(View.GONE);
            holder.transactionProgress.setProgress(progress);
            RelativeLayout.LayoutParams detailParams = new RelativeLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.MATCH_PARENT);
            detailParams.addRule(RelativeLayout.RIGHT_OF, holder.transactionProgress.getId());
            detailParams.addRule(RelativeLayout.CENTER_VERTICAL);
            detailParams.setMargins(Utils.getPixelsFromDps(mContext, 16), Utils.getPixelsFromDps(mContext, 36), 0, 0);
            holder.transactionDetail.setLayoutParams(detailParams);
            holder.transactionDetail.setMaxWidth(Utils.getPixelsFromDps(mContext, 120));
        } else {
            holder.transactionProgress.setVisibility(View.INVISIBLE);
            holder.transactionDate.setVisibility(View.VISIBLE);
            RelativeLayout.LayoutParams startingParams = new RelativeLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            startingParams.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
            startingParams.addRule(RelativeLayout.CENTER_VERTICAL);
            startingParams.setMargins(Utils.getPixelsFromDps(mContext, 16), 0, 0, 0);
            holder.transactionDetail.setLayoutParams(startingParams);
            holder.setIsRecyclable(true);
        }
    }

    private void showTransactionFailed(TxHolder holder, TxUiHolder tx, boolean received) {
        holder.transactionDate.setVisibility(View.INVISIBLE);
        RelativeLayout.LayoutParams params = new RelativeLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        params.addRule(RelativeLayout.RIGHT_OF, holder.transactionFailed.getId());
        params.setMargins(16, 0, 0, 0);
        params.addRule(RelativeLayout.CENTER_VERTICAL, holder.transactionFailed.getId());
        holder.transactionDetail.setLayoutParams(params);
        BaseWalletManager wm = WalletsMaster.getInstance(mContext).getCurrentWallet(mContext);

        if (!received) {
            holder.transactionDetail.setText(String.format(mContext.getString(R.string.Transaction_sendingTo), wm.decorateAddress(tx.getTo())));
        }

    }

//    private void filter(final String query, final boolean[] switches) {
//        String lowerQuery = query.toLowerCase().trim();
//        if (Utils.isNullOrEmpty(lowerQuery) && !switches[0] && !switches[1] && !switches[2] && !switches[3]) {
//            return;
//        }
//        int switchesON = 0;
//        for (boolean i : switches) {
//            if (i) {
//                switchesON++;
//            }
//        }
//
//        final List<TxUiHolder> filteredList = new ArrayList<>();
//        TxUiHolder item;
//        for (int i = 0; i < backUpFeed.size(); i++) {
//            item = backUpFeed.get(i);
//            boolean matchesHash = item.getHashReversed() != null && item.getHashReversed().contains(lowerQuery);
//            boolean matchesAddress = item.getFrom().contains(lowerQuery) || item.getTo().contains(lowerQuery);
//            boolean matchesMemo = item.metaData != null && item.metaData.comment != null && item.metaData.comment.toLowerCase().contains(lowerQuery);
//            if (matchesHash || matchesAddress || matchesMemo) {
//                if (switchesON == 0) {
//                    filteredList.add(item);
//                } else {
//                    boolean willAdd = true;
//                    //filter by sent and this is received
//                    if (switches[0] && item.isReceived()) {
//                        willAdd = false;
//                    }
//                    //filter by received and this is sent
//                    if (switches[1] && !item.isReceived()) {
//                        willAdd = false;
//                    }
//                    BaseWalletManager wallet = WalletsMaster.getInstance(mContext).getCurrentWallet(mContext);
//
//                    int confirms = item.getBlockHeight() == Integer.MAX_VALUE ? 0
//                            : BRSharedPrefs.getLastBlockHeight(mContext, wallet.getIso()) - item.getBlockHeight() + 1;
//                    //complete
//                    if (switches[2] && confirms >= 6) {
//                        willAdd = false;
//                    }
//
//                    //pending
//                    if (switches[3] && confirms < 6) {
//                        willAdd = false;
//                    }
//
//                    if (willAdd) filteredList.add(item);
//                }
//
//            }
//
//        }
//    }

    protected static class TxHolder extends RecyclerView.ViewHolder {
        public RelativeLayout mainLayout;
        public ConstraintLayout constraintLayout;
        public TextView sentReceived;
        public TextView amount;
        public TextView account;
        public TextView status;
        public TextView status_2;
        public TextView timestamp;
        public TextView comment;
        public ImageView arrowIcon;

        public BaseTextView transactionDate;
        public BaseTextView transactionAmount;
        public BaseTextView transactionDetail;
        public Button transactionFailed;
        public ProgressBar transactionProgress;


        public TxHolder(View view) {
            super(view);

            transactionDate = view.findViewById(R.id.tx_date);
            transactionAmount = view.findViewById(R.id.tx_amount);
            transactionDetail = view.findViewById(R.id.tx_description);
            transactionFailed = view.findViewById(R.id.tx_failed_button);
            transactionProgress = view.findViewById(R.id.tx_progress);

        }
    }

}