<?php

namespace App\Form;

use Symfony\Component\Form\AbstractType;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\DateType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\OptionsResolver\OptionsResolver;
use Symfony\Component\Validator\Constraints as Assert;

final class OrderType extends AbstractType
{
    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('customer_id', ChoiceType::class, [
                'label' => 'Customer',
                'placeholder' => 'Select customer',
                'choices' => array_keys($options['customers']),
                'choice_label' => fn($id) => $options['customers'][$id],
                'constraints' => [new Assert\NotBlank()],
            ])
            ->add('order_date', DateType::class, [
                'label' => 'Order date',
                'widget' => 'single_text',
                'input' => 'string',
                'constraints' => [new Assert\NotBlank(), new Assert\Date()],
            ]);

        // Create a quantity field for each available product.
        foreach ($options['products'] as $product) {
            $builder->add('quantity_' . $product['product_id'], TextType::class, [
                'label' => $product['product_name'],
                'required' => false,
                'attr' => [
                    'inputmode' => 'numeric',
                    'placeholder' => '0',
                    'maxlength' => 10,
                    'pattern' => '0|[1-9][0-9]{0,9}',
                ],
                'constraints' => [
                    new Assert\Regex(pattern: '/^(0|[1-9][0-9]{0,9})$/D', message: 'Enter a whole quantity.'),
                ],
            ]);
        }
    }

    public function configureOptions(OptionsResolver $resolver): void
    {
        $resolver->setDefaults([
            'data_class' => null,
        ]);

        $resolver->setRequired(['customers', 'products']);

        $resolver->setAllowedTypes('customers', 'array');
        $resolver->setAllowedTypes('products', 'array');
    }
}
