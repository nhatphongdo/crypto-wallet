//
//  SupportCenterContainer.swift
//  breadwallet
//
//  Created by Adrian Corscadden on 2017-05-02.
//  Copyright © 2017 breadwallet LLC. All rights reserved.
//

import UIKit
import WebKit

class SupportCenterContainer : UIViewController, WKNavigationDelegate {

    func navigate(to: String) {
        if externalLink {
            webViewControl?.load(URLRequest(url: URL(string: to)!))
        }
        else {
            webView?.navigate(to: to)
        }
    }

    init(walletManagers: [String: WalletManager], externalLink: Bool = false) {
        if externalLink {
            let config = WKWebViewConfiguration()
            config.allowsInlineMediaPlayback = true
            config.allowsAirPlayForMediaPlayback = true
            config.mediaTypesRequiringUserActionForPlayback = .all
            config.allowsPictureInPictureMediaPlayback = true
            
            webView = nil
            webViewControl = WKWebView(frame: CGRect.zero, configuration: config)
            webViewControl?.backgroundColor = .darkBackground
            webViewControl?.alpha = 0.0
            webViewControl?.autoresizingMask = [UIViewAutoresizing.flexibleHeight, UIViewAutoresizing.flexibleWidth]
            if #available(iOS 11, *) {
                webViewControl?.scrollView.contentInsetAdjustmentBehavior = .never
            }
        }
        else {
            webViewControl = nil
            let mountPoint = "/support"
            webView = BRWebViewController(bundleName: C.webBundle, mountPoint: mountPoint, walletManagers: walletManagers)
            webView?.startServer()
            webView?.preload()
        }
        self.externalLink = externalLink
        super.init(nibName: nil, bundle: nil)
        if externalLink {
            webViewControl?.navigationDelegate = self
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var headerView = NormalHeaderView(title: "", leftIcon: #imageLiteral(resourceName: "Back"))
    private let webView: BRWebViewController?
    private let webViewControl: WKWebView?
    private let externalLink: Bool
    let blur = UIVisualEffectView()

    override func viewDidLoad() {
        view.backgroundColor = .clear
        if webView != nil {
            addChildViewController(webView!, layout: {
                webView?.view.constrain([
                    webView?.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                    webView?.view.topAnchor.constraint(equalTo: topLayoutGuide.bottomAnchor),
                    webView?.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                    webView?.view.bottomAnchor.constraint(equalTo: bottomLayoutGuide.topAnchor) ])
            })
        }
        if webViewControl != nil {
            view.addSubview(headerView)
            headerView.constrain([
                headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: C.padding[2]),
                headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -C.padding[2]),
                headerView.topAnchor.constraint(equalTo: topLayoutGuide.bottomAnchor),
                headerView.heightAnchor.constraint(equalToConstant: 44)
                ])
            view.addSubview(webViewControl!)
            webViewControl?.constrain([
                webViewControl?.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                webViewControl?.topAnchor.constraint(equalTo: headerView.bottomAnchor),
                webViewControl?.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                webViewControl?.bottomAnchor.constraint(equalTo: bottomLayoutGuide.topAnchor),
                ])
            
            headerView.didLeftTap = { [weak self] in
                self?.dismiss(animated: true, completion: {})
            }
        }
        addTopCorners()
    }

    private func addTopCorners() {
        let path = UIBezierPath(roundedRect: view.bounds, byRoundingCorners: [.topLeft, .topRight], cornerRadii: CGSize(width: 6.0, height: 6.0)).cgPath
        let maskLayer = CAShapeLayer()
        maskLayer.path = path
        webView?.view.layer.mask = maskLayer
        webViewControl?.layer.mask = maskLayer
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        UIView.animate(withDuration: 0.4) {
            self.webViewControl?.alpha = 1.0
        }
    }
    
    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        
    }
}

extension SupportCenterContainer : UIViewControllerTransitioningDelegate {
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return DismissSupportCenterAnimator()
    }

    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return PresentSupportCenterAnimator()
    }
}

class PresentSupportCenterAnimator : NSObject, UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.4
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        let duration = transitionDuration(using: transitionContext)
        guard let toViewController = transitionContext.viewController(forKey: .to) as? SupportCenterContainer else { assert(false, "Missing to view controller"); return }
        guard let toView = transitionContext.view(forKey: .to) else { assert(false, "Missing to view"); return }
        let container = transitionContext.containerView

        let blur = toViewController.blur
        blur.frame = container.frame
        container.addSubview(blur)

        let finalToViewFrame = toView.frame
        toView.frame = toView.frame.offsetBy(dx: 0, dy: toView.frame.height)
        container.addSubview(toView)


        UIView.spring(duration, animations: {
            blur.effect = UIBlurEffect(style: .dark)
            toView.frame = finalToViewFrame
        }, completion: { _ in
            transitionContext.completeTransition(true)
        })

    }
}

class DismissSupportCenterAnimator : NSObject, UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.4
    }

    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard transitionContext.isAnimated else { return }
        let duration = transitionDuration(using: transitionContext)
        guard let fromView = transitionContext.view(forKey: .from) else { assert(false, "Missing from view"); return }
        guard let fromViewController = transitionContext.viewController(forKey: .from) as? SupportCenterContainer else { assert(false, "Missing to view controller"); return }
        let originalFrame = fromView.frame
        UIView.animate(withDuration: duration, animations: {
            fromViewController.blur.effect = nil
            fromView.frame = fromView.frame.offsetBy(dx: 0, dy: fromView.frame.height)
        }, completion: { _ in
            fromView.frame = originalFrame //Because this view gets reused, it's frame needs to be reset everytime
            transitionContext.completeTransition(true)
        })
    }
}
